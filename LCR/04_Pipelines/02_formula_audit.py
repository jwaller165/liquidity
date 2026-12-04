# Databricks notebook source
# DBTITLE 1,Install pyxlsb
# MAGIC %pip install pyxlsb -q

# COMMAND ----------

# DBTITLE 1,Load library
# MAGIC %run ./lib

# COMMAND ----------

# DBTITLE 1,File name parameter
dbutils.widgets.text("file_name", "")
fn = dbutils.widgets.get("file_name").strip() or None

# COMMAND ----------

# DBTITLE 1,Formula decoder header
# MAGIC %md
# MAGIC ## Raw .xlsb formula decoder
# MAGIC pyxlsb returns only cached values, never formulas, so the sheet records are decoded directly.

# COMMAND ----------

# DBTITLE 1,Formula decoder
def iter_records(buf):
    pos = 0; n = len(buf)
    while pos < n:
        rid = 0
        for k in range(2):
            b = buf[pos]; pos += 1; rid |= (b & 0x7F) << (7 * k)
            if not b & 0x80: break
        ln = 0
        for k in range(4):
            b = buf[pos]; pos += 1; ln |= (b & 0x7F) << (7 * k)
            if not b & 0x80: break
        yield rid, buf[pos:pos + ln]; pos += ln

FN = {0:'COUNT',1:'IF',2:'ISNA',3:'ISERROR',4:'SUM',5:'AVERAGE',6:'MIN',7:'MAX',8:'ROW',9:'COLUMN',10:'NA',24:'ABS',25:'INT',26:'SIGN',27:'ROUND',28:'LOOKUP',29:'INDEX',31:'MID',32:'LEN',33:'VALUE',36:'AND',37:'OR',38:'NOT',48:'TEXT',64:'MATCH',65:'DATE',67:'DAY',68:'MONTH',69:'YEAR',74:'NOW',78:'OFFSET',82:'SEARCH',100:'CHOOSE',101:'HLOOKUP',102:'VLOOKUP',111:'CHAR',112:'LOWER',113:'UPPER',115:'LEFT',116:'RIGHT',117:'EXACT',118:'TRIM',119:'REPLACE',120:'SUBSTITUTE',124:'FIND',128:'ISNUMBER',129:'ISTEXT',148:'INDIRECT',169:'COUNTA',212:'ROUNDUP',213:'ROUNDDOWN',221:'TODAY',228:'SUMPRODUCT',336:'CONCATENATE',337:'POWER',344:'SUBTOTAL',345:'SUMIF',346:'COUNTIF',347:'COUNTBLANK',358:'GETPIVOTDATA',480:'IFERROR',481:'COUNTIFS',482:'SUMIFS',483:'AVERAGEIF',484:'AVERAGEIFS'}
FN_ARGS = {1:-1,4:-1,6:-1,7:-1,24:1,25:1,27:2,29:-1,33:1,48:2,64:-1,65:3,67:1,68:1,69:1,102:-1,115:-1,116:-1,31:3,32:1,118:1,212:2,213:2,221:0,2:1,3:1,10:0,38:1,128:1,129:1,480:2}
BIN = {0x03:'+',0x04:'-',0x05:'*',0x06:'/',0x07:'^',0x08:'&',0x09:'<',0x0A:'<=',0x0B:'=',0x0C:'>=',0x0D:'>',0x0E:'<>',0x0F:' ',0x10:',',0x11:':'}

def _ref(row, colw, base=None):
    col = colw & 0x3FFF; rrel = colw & 0x4000; crel = colw & 0x8000
    if base is None:
        return f"{'' if crel else '$'}{colname(col)}{'' if rrel else '$'}{row+1}"
    r = struct.unpack('<i', struct.pack('<I', row))[0] if rrel else row
    c = (col if col < 0x2000 else col - 0x4000) if crel else col
    rr_ = base[0] + r if rrel else r; cc = base[1] + c if crel else c
    return f"{'' if crel else '$'}{colname(cc)}{'' if rrel else '$'}{rr_+1}"

def decode(rgce, xti=None, names=None, base=None):
    st = []; p = 0; n = len(rgce)
    try:
        while p < n:
            t = rgce[p]; p += 1
            if t in BIN:
                b = st.pop(); a = st.pop(); st.append(f"{a}{BIN[t]}{b}")
            elif t == 0x12: st.append('+' + st.pop())
            elif t == 0x13: st.append('-' + st.pop())
            elif t == 0x14: st.append(st.pop() + '%')
            elif t == 0x15: st.append('(' + st.pop() + ')')
            elif t == 0x16: st.append('')
            elif t == 0x17:
                L = struct.unpack_from('<H', rgce, p)[0]; p += 2; st.append('"' + rgce[p:p+2*L].decode('utf-16le', 'replace') + '"'); p += 2*L
            elif t == 0x19:
                a = rgce[p]; p += 1; w = struct.unpack_from('<H', rgce, p)[0]; p += 2
                if a & 0x04: p += 2*(w+1)
                if a & 0x10: st.append('SUM(' + st.pop() + ')')
            elif t == 0x1C: st.append('#ERR'); p += 1
            elif t == 0x1D: st.append('TRUE' if rgce[p] else 'FALSE'); p += 1
            elif t == 0x1E: st.append(str(struct.unpack_from('<H', rgce, p)[0])); p += 2
            elif t == 0x1F:
                v = struct.unpack_from('<d', rgce, p)[0]; p += 8; s = repr(v)
                st.append(s.rstrip('0').rstrip('.') if '.' in s else s)
            elif t in (0x20, 0x40, 0x60): st.append('{array}'); p += 14
            elif t in (0x21, 0x41, 0x61):
                i = struct.unpack_from('<H', rgce, p)[0]; p += 2; k = FN_ARGS.get(i, 1)
                args = [st.pop() for _ in range(max(k, 0))][::-1]; st.append(f"{FN.get(i, 'FN'+str(i))}({','.join(args)})")
            elif t in (0x22, 0x42, 0x62):
                k = rgce[p]; p += 1; i = struct.unpack_from('<H', rgce, p)[0] & 0x7FFF; p += 2
                args = [st.pop() for _ in range(k)][::-1]
                if i == 255: fn = args.pop(0); st.append(f"{fn}({','.join(args)})")
                else: st.append(f"{FN.get(i, 'FN'+str(i))}({','.join(args)})")
            elif t in (0x23, 0x43, 0x63):
                i = struct.unpack_from('<I', rgce, p)[0]; p += 4; st.append((names or {}).get(i, f'NAME{i}'))
            elif t in (0x24, 0x44, 0x64):
                r = struct.unpack_from('<I', rgce, p)[0]; c = struct.unpack_from('<H', rgce, p+4)[0]; p += 6; st.append(_ref(r, c))
            elif t in (0x25, 0x45, 0x65):
                r1, r2 = struct.unpack_from('<II', rgce, p); c1, c2 = struct.unpack_from('<HH', rgce, p+8); p += 12; st.append(_ref(r1, c1) + ':' + _ref(r2, c2))
            elif t in (0x26, 0x46, 0x66): p += 6
            elif t in (0x29, 0x49, 0x69): p += 2
            elif t in (0x2A, 0x4A, 0x6A): p += 6; st.append('#REF!')
            elif t in (0x2B, 0x4B, 0x6B): p += 12; st.append('#REF!')
            elif t in (0x2C, 0x4C, 0x6C):
                r = struct.unpack_from('<I', rgce, p)[0]; c = struct.unpack_from('<H', rgce, p+4)[0]; p += 6; st.append(_ref(r, c, base or (0, 0)))
            elif t in (0x2D, 0x4D, 0x6D):
                r1, r2 = struct.unpack_from('<II', rgce, p); c1, c2 = struct.unpack_from('<HH', rgce, p+8); p += 12
                st.append(_ref(r1, c1, base or (0, 0)) + ':' + _ref(r2, c2, base or (0, 0)))
            elif t in (0x39, 0x59, 0x79):
                x = struct.unpack_from('<H', rgce, p)[0]; i = struct.unpack_from('<I', rgce, p+2)[0]; p += 6; st.append(f'XNAME{x}.{i}')
            elif t in (0x3A, 0x5A, 0x7A):
                x = struct.unpack_from('<H', rgce, p)[0]; r = struct.unpack_from('<I', rgce, p+2)[0]; c = struct.unpack_from('<H', rgce, p+6)[0]; p += 8
                st.append(f"{(xti or {}).get(x, 'XTI'+str(x))}!{_ref(r, c)}")
            elif t in (0x3B, 0x5B, 0x7B):
                x = struct.unpack_from('<H', rgce, p)[0]; r1, r2 = struct.unpack_from('<II', rgce, p+2); c1, c2 = struct.unpack_from('<HH', rgce, p+10); p += 14
                st.append(f"{(xti or {}).get(x, 'XTI'+str(x))}!{_ref(r1, c1)}:{_ref(r2, c2)}")
            elif t in (0x3C, 0x5C, 0x7C): p += 8; st.append('#REF!')
            elif t in (0x3D, 0x5D, 0x7D): p += 14; st.append('#REF!')
            elif t == 0x01: r = struct.unpack_from('<I', rgce, p)[0]; p += 4; st.append(f'SHARED@{r}')
            elif t == 0x18:
                e = rgce[p]; p += 1
                if e == 0x19: p += 12; st.append('[table]')
                else: return '?' + rgce.hex()
            else:
                return '?' + rgce.hex()
        return '=' + (st[-1] if st else '')
    except Exception:
        return '?' + rgce.hex()

def wb_meta(zf):
    sheets = []; rels = {}
    for el in ET.parse(zf.open('xl/_rels/workbook.bin.rels')).getroot(): rels[el.attrib['Id']] = el.attrib['Target']
    buf = zf.read('xl/workbook.bin'); xti_raw = []; names = []; order = []
    for rid, data in iter_records(buf):
        if rid == 156:
            L = struct.unpack_from('<I', data, 8)[0]; rId = data[12:12+2*L].decode('utf-16le')
            p = 12 + 2*L; L2 = struct.unpack_from('<I', data, p)[0]; nm = data[p+4:p+4+2*L2].decode('utf-16le')
            order.append(nm); sheets.append((nm, rels[rId]))
        elif rid == 362:
            cx = struct.unpack_from('<I', data, 0)[0]
            for k in range(cx): xti_raw.append(struct.unpack_from('<Iii', data, 4 + 12*k))
        elif rid == 39:
            try:
                L = struct.unpack_from('<I', data, 9)[0]; names.append(data[13:13+2*L].decode('utf-16le'))
            except Exception: names.append('NAME?')
    xti = {i: (f"'{order[f]}'" if 0 <= f < len(order) else f'EXT{sb}') for i, (sb, f, l) in enumerate(xti_raw)}
    return sheets, xti, {i+1: n for i, n in enumerate(names)}

def sheet_formulas(zf, target, xti, names):
    buf = zf.read('xl/' + target)
    row = -1; cells = []; shared = {}
    for rid, d in iter_records(buf):
        if rid == 0: row = struct.unpack_from('<I', d, 0)[0]
        elif rid in (8, 9, 10, 11):
            col = struct.unpack_from('<I', d, 0)[0]; p = 8
            if rid == 9: val = struct.unpack_from('<d', d, p)[0]; p += 8
            elif rid == 8: L = struct.unpack_from('<I', d, p)[0]; val = d[p+4:p+4+2*L].decode('utf-16le', 'replace'); p += 4 + 2*L
            else: val = d[p]; p += 1
            p += 2; cce = struct.unpack_from('<I', d, p)[0]; cells.append((row, col, val, d[p+4:p+4+cce]))
        elif rid == 427:
            r1, r2, c1, c2 = struct.unpack_from('<IIII', d, 0); cce = struct.unpack_from('<I', d, 16)[0]
            shared[(r1, c1)] = (r1, r2, c1, c2, d[20:20+cce])
    out = []
    for row, col, val, rgce in cells:
        if rgce[:1] == b'\x01':
            anchor = next((v for v in shared.values() if v[0] <= row <= v[1] and v[2] <= col <= v[3]), None)
            f = decode(anchor[4], xti, names, base=(row, col)) if anchor else '=SHARED?'
        else:
            f = decode(rgce, xti, names, base=(row, col))
        out.append((row, col, val, f))
    return out

def loaded_tabs(sheet_names):
    m = {}
    for t, pats in TAB_ALIASES.items():
        s = find_tab(sheet_names, pats)
        if s: m[s] = t
    for s0, t in [('LIQ_CFs_Combined', 'loan_inflows'), ('BS_Combined', 'bs_combined')]:
        if s0 in sheet_names: m[s0] = t
    for t, (pats, _, _) in REPORT_ALIASES.items():
        s = find_tab(sheet_names, pats)
        if s: m[s] = t
    return m

def run_formula_audit(only_name=None):
    schema = "report_date date, source_file string, source_tab string, target_table string, excel_row int, excel_col string, cell string, cached_value string, formula string, scales_by_1e6 boolean, has_100_or_10000 boolean"
    summary = []
    for rd, (path, name, mtime) in select_files(only_name).items():
        recs = []
        with zipfile.ZipFile(path) as zf:
            sheets, xti, names = wb_meta(zf); smap = dict(sheets)
            for s, t in loaded_tabs([x for x, _ in sheets]).items():
                for r, c, v, f in sheet_formulas(zf, smap[s], xti, names):
                    recs.append((rd, name, s, t, r + 1, colname(c), f"{colname(c)}{r+1}", None if v is None else str(v), f,
                                 bool(re.search(r"[*/]\s*(1000000|1E\+?0?6)\b", f)),
                                 bool(re.search(r"(?<![\w.$])(100|10000)(?![\w.])|%", f.replace('"', '')))))
        (spark.createDataFrame(recs, schema).withColumn("audited_at", F.current_timestamp())
             .write.mode("overwrite").option("replaceWhere", f"report_date = '{rd}'").option("mergeSchema", "true")
             .saveAsTable(f"{TGT}.stscr_formula_audit"))
        summary.append((str(rd), name, len(recs), sum(r[9] for r in recs), sum(r[10] for r in recs), sum(r[8].startswith('?') for r in recs)))
    return summary

# COMMAND ----------

# DBTITLE 1,Run formula audit
summary = run_formula_audit(fn)
summary_df = spark.createDataFrame(summary, "report_date string, source_file string, formula_cells long, scales_by_1e6 long, has_100_or_10000 long, undecoded long")
display(summary_df)