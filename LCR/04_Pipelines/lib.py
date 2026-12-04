# Databricks notebook source
# DBTITLE 1,Title
# MAGIC %md
# MAGIC # STSCR workbook extractor library
# MAGIC
# MAGIC Shared functions for reading STSCR_MMDDYY[_V2].xlsb workbooks into finance.preproc tables. No run code; use `%run ./lib` from the extract and audit notebooks.

# COMMAND ----------

# DBTITLE 1,Config header
# MAGIC %md
# MAGIC ## Config

# COMMAND ----------

# DBTITLE 1,Config
import re, datetime, zipfile, struct, xml.etree.ElementTree as ET
from pyxlsb import open_workbook
from pyspark.sql import functions as F, types as T

VOL = "/Volumes/finance/staging/imports/incoming"
TGT = "finance.preproc"
FNAME_RE = re.compile(r"^STSCR_(\d{2})(\d{2})(\d{2})(_V2)?\.xlsb$", re.I)

# target table -> tab name patterns (newest layout first, then older layouts)
TAB_ALIASES = {
  "fhlb_inventory": [r"^FHLB Inventory$"],
  "brokered_nmd": [r"^Brokered NMD$", r"^Brokered NMD_Combined$"],
  "brokered_cd": [r"^Brokered CD$", r"^Brokered CD_Combined$"],
  "debt_inventory": [r"^Debt Inventory$"],
  "pledged_securities": [r"^Pledged Securities$", r"^SNV Pledged Securities$"],
  "pnfp_securities": [r"^PNFP Securities$"],
  "snv_unfunded_commitments": [r"^Loan Detail - All(_\d{6})?$", r"^SVP Loan$"],
  "pnfp_unfunded_commitments": [r"^PNFP Unfunded Commitments$", r"^PNFP Unfunded Commiments$"],
  "deposit_mapping": [r"^Mapping$"],
}
# report tabs kept for tie-out: (patterns, columns kept, max rows)
REPORT_ALIASES = {
  "wb_stscr_summary": ([r"^STSCR$"], 12, 40),
  "wb_net_outflows": ([r"^Net Outflows$", r"^Outflows$"], 20, 62),
  "wb_oth_funding": ([r"^Oth Funding\s*$"], 12, None),
  "wb_capacity": ([r"^Capacity"], 20, None),
}
# inventory tabs: the data block ends at the first blank row (recon/total blocks sit below it)
STOP_AT_BLANK = {"fhlb_inventory", "brokered_nmd", "brokered_cd", "debt_inventory", "pledged_securities", "pnfp_securities"}
# columns typed in percent points in the workbook (4.35 = 4.35%) -> stored as decimals (0.0435)
PP_TO_DECIMAL = {"pledged_securities": ["couponrate"], "pnfp_securities": ["percent_pledged"]}
# CUSIP columns: Excel turns some CUSIPs into numbers (927793E54 -> 9.27793E+59) or drops leading zeros
CUSIP_COLS = {"pledged_securities": ["cusip"], "pnfp_securities": ["cusip"]}
# identifier columns are excluded from the 100B amount check
ID_COL_RE = re.compile(r"account|cusip|reference|instrument|advance|_id$|^id$|number|tax", re.I)
AMOUNT_LIMIT = 1e11   # only deposits should exceed 100B, and deposits are not in these raw tables

# COMMAND ----------

# DBTITLE 1,Helpers header
# MAGIC %md
# MAGIC ## Helpers

# COMMAND ----------

# DBTITLE 1,Helpers
def is_num(v): return isinstance(v, (int, float)) and not isinstance(v, bool)
def to_str(v):
    if v is None: return None
    if isinstance(v, float) and v.is_integer() and abs(v) < 1e15: return str(int(v))
    s = str(v).strip()
    return s if s != "" else None
def clean_name(h):
    return re.sub(r"[^0-9a-zA-Z]+", "_", str(h).strip()).strip("_").lower() or "col"
def colname(c):
    s = ""; c += 1
    while c: c, r = divmod(c - 1, 26); s = chr(65 + r) + s
    return s
def find_tab(sheets, pats):
    for p in pats:
        for s in sheets:
            if re.match(p, s.strip(), re.I): return s
    return None
def sheet_rows(wb, sheet):
    with wb.get_sheet(sheet) as sh:
        return [[c.v for c in r] for r in sh.rows()]
def header_row(rows, maxscan=10):
    for i, r in enumerate(rows[:maxscan]):
        if len([v for v in r if v is not None and not is_num(v) and str(v).strip()]) >= 3: return i
    return 0
def fix_cusip(raw):
    if raw is None: return None
    if is_num(raw):
        if float(raw).is_integer() and abs(raw) < 1e15: return str(int(raw)).zfill(9)
        m = re.match(r"^(\d)(?:\.(\d+))?e\+?(\d+)$", f"{raw:.15g}")
        if m:
            digits = m[1] + (m[2] or ""); return f"{digits}E{int(m[3]) - (len(digits) - 1)}"
    return to_str(raw)

# COMMAND ----------

# DBTITLE 1,File selection header
# MAGIC %md
# MAGIC ## File selection

# COMMAND ----------

# DBTITLE 1,File selection
def select_files(only_name=None):
    """One file per report date: names STSCR_MMDDYY[_V2].xlsb; _V2 wins, then latest modified."""
    picked = {}
    for f in dbutils.fs.ls(VOL):
        m = FNAME_RE.match(f.name)
        if not m: continue
        mm, dd, yy, v2 = m.groups()
        rd = datetime.date(2000 + int(yy), int(mm), int(dd))
        key = (1 if v2 else 0, f.modificationTime)
        if rd not in picked or key > picked[rd][0]:
            picked[rd] = (key, f.path.replace("dbfs:", ""), f.name, f.modificationTime)
    out = {rd: v[1:] for rd, v in sorted(picked.items())}
    if only_name:
        out = {rd: v for rd, v in out.items() if v[1].lower() == only_name.lower()}
    return out

# COMMAND ----------

# DBTITLE 1,Tab parsers header
# MAGIC %md
# MAGIC ## Tab parsers

# COMMAND ----------

# DBTITLE 1,Tab parsers
def generic_block(rows, table):
    h = header_row(rows); cols = []
    for v in rows[h]:
        if v is None or str(v).strip() == "" or is_num(v): break
        cols.append(clean_name(v))
    seen = {}; names = []
    for c in cols:
        seen[c] = seen.get(c, 0) + 1; names.append(c if seen[c] == 1 else f"{c}_{seen[c]}")
    cus = [names.index(c) for c in CUSIP_COLS.get(table, []) if c in names]
    pp = [names.index(c) for c in PP_TO_DECIMAL.get(table, []) if c in names]
    data = []
    for i, r in enumerate(rows[h + 1:], start=h + 1):
        raw = (r + [None] * len(names))[:len(names)]
        vals = [to_str(v) for v in raw]
        if all(v is None for v in vals):
            if table in STOP_AT_BLANK and data: break
            continue
        for j in cus: vals[j] = fix_cusip(raw[j])
        for j in pp:
            if is_num(raw[j]): vals[j] = to_str(raw[j] / 100)
        data.append([i] + vals)
    return ["source_row"] + names, data

def liq_cfs_block(rows):
    data = []
    for i, r in enumerate(rows):
        r = (r + [None] * 5)[:5]; lab = to_str(r[0])
        if lab is None or lab.startswith("Periods="): continue
        if not any(is_num(x) for x in (r[1], r[3], r[4])): continue
        data.append([i, lab, to_str(r[1]), to_str(r[3]), to_str(r[4])])
    return ["source_row", "category", "amort_cf_m1", "matu_cf_m1", "total_cf_m1"], data

def bs_block(rows):
    for h, r in enumerate(rows[:30]):
        nums = [j for j, v in enumerate(r) if is_num(v) and 40000 < v < 60000]
        if len(nums) >= 3: break
    else:
        raise ValueError("BS_Combined header not found")
    first = nums[0]; data = []
    for i, r in enumerate(rows[h + 1:], start=h + 1):
        r = r + [None] * (first + 3)
        lab = [to_str(v) for v in r[:first]]; bal = [to_str(v) for v in r[first:first + 3]]
        if all(v is None for v in lab + bal): continue
        if first >= 4: c1, c2, acct, name = lab[0], lab[1], lab[2], lab[3]
        else: c1, c2, acct, name = None, None, (lab[1] if first > 1 else None), lab[0]
        data.append([i, c1, c2, acct, name] + bal)
    return ["source_row", "category_1", "category", "gl_acct", "gl_acct_name", "snv_balance", "pnfp_balance", "all_balance"], data

def report_block(rows, ncols):
    data = []
    for i, r in enumerate(rows):
        vals = [to_str(v) for v in (r + [None] * ncols)[:ncols]]
        if any(v is not None for v in vals): data.append([i] + vals)
    return ["source_row"] + [f"c{j}" for j in range(ncols)], data

def internal_asof(res):
    for r in res.get("wb_stscr_summary", (None, []))[1][:6]:
        for v in r[1:]:
            if v is None: continue
            try:
                f = float(v)
                if 40000 < f < 60000: return datetime.date(1899, 12, 30) + datetime.timedelta(days=int(f))
            except ValueError:
                s = v.strip()
                m = re.match(r"^(?:As of\s+)?([A-Za-z]+)\s+(\d{1,2}),\s*(\d{4})$", s)
                if m: return datetime.datetime.strptime(f"{m[1]} {m[2]} {m[3]}", "%B %d %Y").date()
                m = re.match(r"^As of\s+(\d{1,2})/(\d{1,2})/(\d{4})$", s)
                if m: return datetime.date(int(m[3]), int(m[1]), int(m[2]))
    return None

def extract(path):
    out, tabs = {}, {}
    with open_workbook(path) as wb:
        sheets = wb.sheets
        for t, pats in TAB_ALIASES.items():
            s = find_tab(sheets, pats)
            if s: out[t] = generic_block(sheet_rows(wb, s), t); tabs[t] = s
        s = find_tab(sheets, [r"^LIQ_CFs_Combined$"])
        if s: out["loan_inflows"] = liq_cfs_block(sheet_rows(wb, s)); tabs["loan_inflows"] = s
        s = find_tab(sheets, [r"^BS_Combined$"])
        if s: out["bs_combined"] = bs_block(sheet_rows(wb, s)); tabs["bs_combined"] = s
        for t, (pats, nc, mr) in REPORT_ALIASES.items():
            s = find_tab(sheets, pats)
            if s:
                rows = sheet_rows(wb, s); out[t] = report_block(rows[:mr] if mr else rows, nc); tabs[t] = s
    return out, tabs

# COMMAND ----------

# DBTITLE 1,Quality checks header
# MAGIC %md
# MAGIC ## Quality checks

# COMMAND ----------

# DBTITLE 1,Quality checks
def quality_checks(rd, name, asof, res, tabs):
    chk = []
    chk.append(("workbook_date_matches_name", None, "PASS" if asof == rd else "WARN", f"workbook as-of {asof}, file name {rd}"))
    expected = set(TAB_ALIASES) | {"loan_inflows", "bs_combined"} | set(REPORT_ALIASES)
    for t in sorted(expected - set(res)):
        if t == "pnfp_securities": continue   # only in Feb-Jul 2026 layouts
        chk.append(("tab_missing", t, "WARN", "no matching tab"))
    for t, (cols, data) in res.items():
        chk.append(("row_count", t, "INFO", str(len(data))))
        for j, c in enumerate(cols[1:], start=1):
            if ID_COL_RE.search(c): continue
            over = []
            for r in data:
                try:
                    if r[j] is not None and abs(float(r[j])) >= AMOUNT_LIMIT: over.append(r[0] + 1)
                except ValueError: pass
            if over: chk.append(("amount_over_100b", f"{t}.{c}", "FAIL", f"excel rows {over[:10]}"))
        for c in PP_TO_DECIMAL.get(t, []):
            if c in cols:
                j = cols.index(c)
                bad = [r[0] + 1 for r in data if r[j] not in (None,) and re.match(r"^-?[\d.eE+-]+$", r[j]) and float(r[j]) > 1]
                chk.append(("percent_as_decimal", f"{t}.{c}", "FAIL" if bad else "PASS", f"rows over 1: {bad[:10]}"))
    return [(rd, name, a, b, c, d) for a, b, c, d in chk]

# COMMAND ----------

# DBTITLE 1,Writes header
# MAGIC %md
# MAGIC ## Writes

# COMMAND ----------

# DBTITLE 1,Writes
def write_extract(rd, name, mtime, res, tabs, asof):
    counts = {}
    for t, (cols, data) in res.items():
        schema = T.StructType([T.StructField("source_row", T.IntegerType())] + [T.StructField(c, T.StringType()) for c in cols[1:]])
        df = (spark.createDataFrame(data, schema)
              .withColumn("report_date", F.lit(rd).cast("date"))
              .withColumn("workbook_asof_date", F.lit(asof).cast("date"))
              .withColumn("source_file", F.lit(name)).withColumn("source_tab", F.lit(tabs[t]))
              .withColumn("file_modified_at", F.lit(datetime.datetime.fromtimestamp(mtime / 1000, datetime.timezone.utc).replace(tzinfo=None)))
              .withColumn("ingested_at", F.current_timestamp()))
        (df.write.format("delta").mode("overwrite").option("replaceWhere", f"report_date = '{rd}'")
           .option("mergeSchema", "true").saveAsTable(f"{TGT}.stscr_raw_{t}"))
        counts[t] = len(data)
    return counts

def write_checks(rows, rd):
    df = spark.createDataFrame(rows, "report_date date, source_file string, check_name string, target string, status string, detail string") \
              .withColumn("checked_at", F.current_timestamp())
    df.write.format("delta").mode("overwrite").option("replaceWhere", f"report_date = '{rd}'").saveAsTable(f"{TGT}.stscr_quality_checks")

def run_extract(only_name=None):
    log = []
    for rd, (path, name, mtime) in select_files(only_name).items():
        try:
            res, tabs = extract(path); asof = internal_asof(res)
            counts = write_extract(rd, name, mtime, res, tabs, asof)
            write_checks(quality_checks(rd, name, asof, res, tabs), rd)
            log.append((rd, name, asof, "SUCCESS", sum(counts.values()), None))
        except Exception as e:
            log.append((rd, name, None, "FAILED", 0, f"{type(e).__name__}: {str(e)[:500]}"))
    if log:
        (spark.createDataFrame(log, "report_date date, source_file string, workbook_asof_date date, status string, rows_loaded long, error string")
              .withColumn("loaded_at", F.current_timestamp())
              .write.mode("append").saveAsTable(f"{TGT}.stscr_load_log"))
    return log