# Databricks notebook source
# DBTITLE 1,Title
# MAGIC %md
# MAGIC # STSCR LCR calc and tie-out
# MAGIC
# MAGIC Builds Full LCR, Modified LCR and STSCR from the `finance.preproc.stscr_raw_*` tables in two scenarios, and ties them to the workbook STSCR tab.
# MAGIC
# MAGIC * **workbook**: every line from the workbook Net Outflows tab. This must match the STSCR tab exactly (status PASS/FAIL).
# MAGIC * **new_method**: deposit lines replaced by the LCR line mapping on `finance.staging.deposits_reg`; brokered, FFP, FHLB and debt replaced by `finance.staging.lcr_wholesale_funding`. Secured deposits, public funds, due to banks, repos, collateral, unfunded commitments, loan inflows and HQLA stay from the workbook. Source months are matched to `report_date` by month.
# MAGIC
# MAGIC Formulas (all $MM):
# MAGIC * Full LCR = HQLA / (outflows - min(inflows, 75% x outflows))
# MAGIC * Modified LCR = HQLA / (70% x outflows - min(70% x inflows, 75% x 70% x outflows))
# MAGIC * STSCR = (HQLA + FHLB capacity) / (70% x (outflows - non-collateralized public funds outflow) - min(70% x inflows, 75% cap) + non-collateralized public funds balance)
# MAGIC
# MAGIC Outputs: `stscr_lcr_rate_assumptions`, `stscr_lcr_lines`, `stscr_lcr_ratios`, `stscr_lcr_tieout`, `stscr_lcr_wholesale_compare`.

# COMMAND ----------

# DBTITLE 1,Config and rate assumptions
from functools import reduce
from pyspark.sql import functions as F
TGT = "finance.preproc"

# rate assumptions for the new_method lines: (source, line_key, label, lcr_rate, note)
RATES = [
 ("deposits_reg","1.01","Stable Retail - Insured (NMD and TD >30d)",0.03,"workbook Stable Retail"),
 ("deposits_reg","1.02","Stable Retail - Insured TDs <=30d",1.00,"workbook CDs mature <=30 days"),
 ("deposits_reg","1.03","Other Retail - Uninsured (NMD and TD >30d)",0.10,"workbook Other Retail"),
 ("deposits_reg","1.04","Other Retail - Uninsured TDs <=30d",1.00,"workbook CDs mature <=30 days"),
 ("deposits_reg","2.01","Consumer ICS/CDARS - Insured (NMD and >30d)",0.10,"workbook Consumer ICS / CDARS >30d"),
 ("deposits_reg","2.02","CDARS maturing <=30d - Insured",1.00,"workbook CDARS <=30d"),
 ("deposits_reg","2.03","Consumer ICS - Uninsured (NMD and >30d)",0.10,"assumed same as insured reciprocal"),
 ("deposits_reg","2.04","Consumer ICS - Uninsured <=30d",1.00,"maturing <=30d"),
 ("deposits_reg","2.05","Insured Affiliated Sweeps (BDSP)",0.10,"workbook BDSP"),
 ("deposits_reg","3.01","Operational Commercial - Insured",0.05,"workbook Operational Insured"),
 ("deposits_reg","3.02","Operational Commercial - Uninsured",0.25,"workbook Operational Uninsured"),
 ("deposits_reg","3.03","Non-Operational Commercial - Insured",0.20,"workbook Non-Op Insured"),
 ("deposits_reg","3.04","Non-Operational Commercial - Uninsured",0.40,"workbook Non-Op Uninsured"),
 ("deposits_reg","3.05","Wholesale TDs maturing <=30d",1.00,"workbook CDs mature <=30 days"),
 ("deposits_reg","3.06","Insured TDs maturing >30d",0.00,"outside 30-day window"),
 ("deposits_reg","3.07","Uninsured TDs maturing >30d",0.00,"outside 30-day window"),
 ("deposits_reg","3.08","Commercial ICS - Reciprocal NMDs",0.20,"workbook Commercial ICS"),
 ("deposits_reg","3.09","Commercial ICS - Reciprocal TDs <=30d",1.00,"workbook CDARS <=30d"),
 ("deposits_reg","3.10","Commercial ICS - Reciprocal TDs >30d",0.20,"workbook CDARS >30d commercial"),
 ("deposits_reg","3.14","Financial Sector Entity - Non-Operational",1.00,"reg rate; workbook has no FSE line - confirm"),
 ("lcr_wholesale_funding","BrokeredNMD","Brokered NMD",0.25,"workbook Brokered NMD"),
 ("lcr_wholesale_funding","BrokeredTermNMDGT30","Brokered Term NMD >30d",0.10,"workbook Brokered Term NMD"),
 ("lcr_wholesale_funding","BrokeredTermNMDLT30","Brokered Term NMD <=30d",1.00,"maturing <=30d"),
 ("lcr_wholesale_funding","BrokeredCDGT30","Brokered CDs mat >30 days",0.10,"workbook"),
 ("lcr_wholesale_funding","BrokeredCDLT30","Brokered CDs mat <=30 days",1.00,"workbook"),
 ("lcr_wholesale_funding","FedFundsPurchasedLT30","Fed Funds Purchased <=30d",1.00,"workbook"),
 ("lcr_wholesale_funding","FedFundsPurchasedGT30","Fed Funds Purchased >30d",0.00,"outside 30-day window"),
 ("lcr_wholesale_funding","FHLBAdvanceLT30","FHLB advance <=30d",0.25,"workbook Secured Funding - FHLB"),
 ("lcr_wholesale_funding","FHLBAdvanceGT30","FHLB advance >30d",0.00,"outside 30-day window"),
 ("lcr_wholesale_funding","LTDSeniorLT30","LT debt <=30d",1.00,"workbook Debt mat <=30 days"),
 ("lcr_wholesale_funding","LTDSubordinatedLT30","LT debt <=30d",1.00,"workbook Debt mat <=30 days"),
 ("lcr_wholesale_funding","LTDTrustPreferredLT30","LT debt <=30d",1.00,"workbook Debt mat <=30 days"),
 ("lcr_wholesale_funding","LTDSeniorGT30","LT debt >30d",0.00,"outside 30-day window"),
 ("lcr_wholesale_funding","LTDSubordinatedGT30","LT debt >30d",0.00,"outside 30-day window"),
 ("lcr_wholesale_funding","LTDTrustPreferredGT30","LT debt >30d",0.00,"outside 30-day window"),
]
MODIFIED_FACTOR = 0.70      # Modified LCR and STSCR use 70% of LCR outflows and inflows
INFLOW_CAP = 0.75           # inflows capped at 75% of outflows
# workbook section-1 lines replaced in the new_method scenario (label prefix)
DEPOSIT_LINES = ["Stable Retail","Other Retail","BDSP","Consumer ICS","CDARS mature","CDs mature","Non-Operational Commercial","Operational Commercial","Commercial ICS"]
WHOLESALE_LINES = ["Brokered NMD","Brokered Term NMD","Brokered CDs","Fed Funds Purchased","Debt mat","Secured Funding - FHLB"]

spark.createDataFrame(RATES, "source string, line_key string, line_label string, lcr_rate double, note string") \
     .write.mode("overwrite").option("overwriteSchema","true").saveAsTable(f"{TGT}.stscr_lcr_rate_assumptions")

def num(c): return F.expr(f"try_cast({c} AS DOUBLE)")

# COMMAND ----------

# DBTITLE 1,New-method deposit lines (from LCR Line Mapping)
# Same class map and core_deposits_flag as DepositsPlus/explorations/LCR/LCR Line Mapping (deposits_lcr_lines).
# Brokered (2.06-2.09) comes from lcr_wholesale_funding; secured (8.x) and unmapped classes stay with the workbook secured lines.
DEPOSIT_LINES_SQL = """
WITH cm AS (SELECT * FROM VALUES
 ('BDSPLT30','LEDGER',NULL,'2.05'),('BrokeredNMDLT30','LEDGER',NULL,'2.08'),('BrokeredTimeGT30','LEDGER',NULL,'2.07'),('BrokeredTimeLT30','LEDGER',NULL,'2.06'),
 ('FSEOperationalInsured','SPLIT','3.01','3.14'),('FSEOperationalUninsured','SPLIT','3.02','3.14'),('FSEReciprocalNMD','LEDGER',NULL,'3.14'),
 ('FSEReciprocalTimeGT30','LEDGER',NULL,'3.14'),('FSEReciprocalTimeLT30','LEDGER',NULL,'3.14'),('FSETraditionalNMD','LEDGER',NULL,'3.14'),
 ('FSETraditionalTimeGT30','LEDGER',NULL,'3.14'),('FSETraditionalTimeLT30','LEDGER',NULL,'3.14'),
 ('NFSEOperationalInsured','SPLIT','3.01','3.03'),('NFSEOperationalUninsured','SPLIT','3.02','3.04'),
 ('RetailReciprocalInsuredNMD','LEDGER',NULL,'2.01'),('RetailReciprocalInsuredTimeGT30','LEDGER',NULL,'2.01'),('RetailReciprocalInsuredTimeLT30','LEDGER',NULL,'2.02'),
 ('RetailReciprocalUninsuredNMD','LEDGER',NULL,'2.03'),('RetailReciprocalUninsuredTimeGT30','LEDGER',NULL,'2.03'),('RetailReciprocalUninsuredTimeLT30','LEDGER',NULL,'2.04'),
 ('RetailTraditionalInsuredNMD','LEDGER',NULL,'1.01'),('RetailTraditionalInsuredTimeGT30','LEDGER',NULL,'1.01'),('RetailTraditionalInsuredTimeLT30','LEDGER',NULL,'1.02'),
 ('RetailTraditionalUninsuredNMD','LEDGER',NULL,'1.03'),('RetailTraditionalUninsuredTimeGT30','LEDGER',NULL,'1.03'),('RetailTraditionalUninsuredTimeLT30','LEDGER',NULL,'1.04'),
 ('SecuredPSENMD','LEDGER',NULL,'8.01'),('SecuredPSETimeLT30','LEDGER',NULL,'8.01'),('SecuredPSETimeGT30','LEDGER',NULL,'8.01'),
 ('SecuredNonPSENMD','LEDGER',NULL,'8.02'),('SecuredNonPSETimeLT30','LEDGER',NULL,'8.02'),('SecuredNonPSETimeGT30','LEDGER',NULL,'8.02'),
 ('WholesaleReciprocalInsuredNMD','LEDGER',NULL,'3.08'),('WholesaleReciprocalInsuredTimeGT30','LEDGER',NULL,'3.10'),('WholesaleReciprocalInsuredTimeLT30','LEDGER',NULL,'3.09'),
 ('WholesaleReciprocalUninsuredNMD','LEDGER',NULL,'3.08'),('WholesaleReciprocalUninsuredTimeGT30','LEDGER',NULL,'3.10'),('WholesaleReciprocalUninsuredTimeLT30','LEDGER',NULL,'3.09'),
 ('WholesaleTraditionalInsuredNMD','LEDGER',NULL,'3.03'),('WholesaleTraditionalInsuredTimeGT30','LEDGER',NULL,'3.06'),('WholesaleTraditionalInsuredTimeLT30','LEDGER',NULL,'3.05'),
 ('WholesaleTraditionalUninsuredNMD','LEDGER',NULL,'3.04'),('WholesaleTraditionalUninsuredTimeGT30','LEDGER',NULL,'3.07'),('WholesaleTraditionalUninsuredTimeLT30','LEDGER',NULL,'3.05')
 AS t(lcr_class, rule, line_number_op, line_number)),
reg AS (
  SELECT r.asofdate, TRIM(r.legacy_bank) legacy_bank, TRIM(r.lcr_class) lcr_class, r.ledger_balance, r.op_balance,
    CASE WHEN r.internal_flag <> 'N' THEN 'N'
         WHEN r.product_type = 'Brokered' AND COALESCE(r.subproduct_group,'') <> 'LIDs' THEN 'N'
         WHEN TRIM(r.lcr_class) LIKE 'Brokered%' AND CAST(r.gl_bs_acct AS STRING) IN ('2101509','2268035','2101632') THEN 'N'
         ELSE 'Y' END core_deposits_flag
  FROM finance.staging.deposits_reg r WHERE r.eobm_flag='Y' AND r.asofdate >= DATE'2026-01-01'),
legs AS (
  SELECT reg.*, cm.line_number, CASE WHEN cm.rule='SPLIT' THEN reg.ledger_balance-COALESCE(reg.op_balance,0) ELSE reg.ledger_balance END line_balance
  FROM reg LEFT JOIN cm ON cm.lcr_class=reg.lcr_class
  UNION ALL
  SELECT reg.*, cm.line_number_op, COALESCE(reg.op_balance,0) FROM reg JOIN cm ON cm.lcr_class=reg.lcr_class AND cm.rule='SPLIT')
SELECT last_day(asofdate) report_month, asofdate source_asofdate, line_number line_key, SUM(line_balance)/1e6 balance_mm
FROM legs
WHERE core_deposits_flag='Y' AND line_number IS NOT NULL AND line_number NOT LIKE '8.%' AND line_number NOT IN ('2.06','2.07','2.08','2.09')
GROUP BY ALL
"""

# COMMAND ----------

# DBTITLE 1,LCR lines (workbook and new_method)
# workbook lines: section 1 of Net Outflows = LCR lines above the 'Net Outflows' row
no = spark.table(f"{TGT}.stscr_raw_wb_net_outflows")
net_row = no.filter(F.trim("c0") == "Net Outflows").groupBy("report_date").agg(F.min("source_row").alias("net_row"))
wb_lines = (no.join(net_row, "report_date")
   .filter((F.col("source_row") > 0) & (F.col("source_row") < F.col("net_row")) & num("c4").isNotNull())
   .select("report_date", "source_row",
           F.trim("c0").alias("line_label"), F.trim("c1").alias("insured"),
           num("c2").alias("balance_mm"), num("c3").alias("lcr_rate"), num("c4").alias("outflow_mm"))
   .withColumn("is_inflow", F.col("line_label").contains("Loan Inflows"))
   .withColumn("line_group", F.expr("CASE " +
        " ".join([f"WHEN line_label LIKE '{p}%' THEN 'deposits'" for p in DEPOSIT_LINES]) + " " +
        " ".join([f"WHEN line_label LIKE '{p}%' THEN 'wholesale'" for p in WHOLESALE_LINES]) +
        " WHEN line_label LIKE 'Non-Collateralized Pub%' THEN 'noncollat_public_funds'"
        " WHEN line_label LIKE '%Loan Inflows%' THEN 'inflows' ELSE 'other' END"))
   .withColumn("outflow_mm", F.when(F.col("is_inflow"), -F.abs("outflow_mm")).otherwise(F.col("outflow_mm"))))

# new-method replacement lines
dep = spark.sql(DEPOSIT_LINES_SQL)
wf = spark.sql("""SELECT last_day(asofdate) report_month, asofdate source_asofdate, lcr_class line_key,
                         SUM(current_balance)/1e6 balance_mm
                  FROM finance.staging.lcr_wholesale_funding GROUP BY ALL""")
rates = spark.table(f"{TGT}.stscr_lcr_rate_assumptions")
new_src = (dep.withColumn("source", F.lit("deposits_reg")).withColumn("line_group", F.lit("deposits"))
           .unionByName(wf.withColumn("source", F.lit("lcr_wholesale_funding")).withColumn("line_group", F.lit("wholesale")))
           .join(rates.select("source","line_key","line_label","lcr_rate"), ["source","line_key"], "left"))
dates = wb_lines.select("report_date").distinct()
new_lines = (new_src.join(dates, F.last_day("report_date") == F.col("report_month"))
   .select("report_date", F.lit(None).cast("int").alias("source_row"),
           F.coalesce("line_label","line_key").alias("line_label"), F.lit(None).cast("string").alias("insured"),
           "balance_mm", "lcr_rate", (F.col("balance_mm")*F.col("lcr_rate")).alias("outflow_mm"),
           F.lit(False).alias("is_inflow"), "line_group", "source", "line_key", "source_asofdate"))
# new_method only for dates where both deposits_reg and lcr_wholesale_funding have the month
new_dates = (new_lines.groupBy("report_date")
   .agg(F.max(F.when(F.col("source")=="deposits_reg",1)).alias("has_dep"),
        F.max(F.when(F.col("source")=="lcr_wholesale_funding",1)).alias("has_wf"))
   .filter("has_dep=1 AND has_wf=1").select("report_date"))

wb_tagged = (wb_lines.withColumn("source", F.lit("workbook")).withColumn("line_key", F.lit(None).cast("string"))
                     .withColumn("source_asofdate", F.col("report_date")))
s_wb = wb_tagged.withColumn("scenario", F.lit("workbook"))
s_new = (wb_tagged.filter(~F.col("line_group").isin("deposits","wholesale"))
         .unionByName(new_lines)
         .join(new_dates, "report_date")
         .withColumn("scenario", F.lit("new_method")))
lines = s_wb.unionByName(s_new)
lines.write.mode("overwrite").option("overwriteSchema","true").saveAsTable(f"{TGT}.stscr_lcr_lines")
lines = spark.table(f"{TGT}.stscr_lcr_lines")

# COMMAND ----------

# DBTITLE 1,HQLA from workbook STSCR tab
sm = spark.table(f"{TGT}.stscr_raw_wb_stscr_summary")
# Jul 2026+ layout has the labels one column to the right (c1) and values in c2-c4; older layout has labels in c0
LABELS = ["Level 1","Level 2A","Level 2B","HQLA Limit","FHLB Capacity","Total HQLA","Outflows","Inflows","Cont Pledged Securities","Net Cash Outflows","STSCR"]
shift = F.trim("c1").isin(LABELS) & ~F.coalesce(F.trim("c0").isin(LABELS), F.lit(False))
sm = sm.select("report_date",
               F.when(shift, F.trim("c1")).otherwise(F.trim("c0")).alias("label"),
               F.when(shift, F.col("c2")).otherwise(F.col("c1")).alias("v_full"),
               F.when(shift, F.col("c3")).otherwise(F.col("c2")).alias("v_mod"),
               F.when(shift, F.col("c4")).otherwise(F.col("c3")).alias("v_stscr"))
def srow(label, col):
    return F.max(F.when(F.col("label") == label, num(col)))
hqla = sm.groupBy("report_date").agg(
    srow("Level 1","v_full").alias("level1"), srow("Level 2A","v_full").alias("level2a"), srow("Level 2B","v_full").alias("level2b"),
    srow("FHLB Capacity","v_stscr").alias("fhlb_capacity"),
    *[srow(lab, f"v_{s}").alias(f"wb_{k}_{s}") for s in ["full","mod","stscr"]
      for k, lab in [("hqla","Total HQLA"),("out","Outflows"),("in","Inflows"),("nco","Net Cash Outflows"),("ratio","STSCR")]])
# regulatory caps on level 2 (post-haircut): L2B <= 15% and L2 <= 40% of HQLA
hqla = (hqla.withColumn("l2b_excess", F.greatest(F.lit(0.0), F.col("level2b") - 15/85*(F.col("level1")+F.col("level2a"))))
            .withColumn("l2_excess", F.greatest(F.lit(0.0), F.col("level2a") + F.col("level2b") - F.col("l2b_excess") - 2/3*F.col("level1")))
            .withColumn("hqla", F.col("level1")+F.col("level2a")+F.col("level2b")-F.col("l2b_excess")-F.col("l2_excess")))

# COMMAND ----------

# DBTITLE 1,Ratios
agg = lines.groupBy("report_date","scenario").agg(
    F.sum(F.when(~F.col("is_inflow"), F.col("outflow_mm"))).alias("outflows"),
    F.sum(F.when(F.col("is_inflow"), -F.col("outflow_mm"))).alias("inflows"),
    F.sum(F.when(F.col("line_group")=="noncollat_public_funds", F.col("outflow_mm"))).alias("ncpf_outflow"),
    F.sum(F.when(F.col("line_group")=="noncollat_public_funds", F.col("balance_mm"))).alias("ncpf_balance"))
a = agg.join(hqla, "report_date")
def ratio(kind, hq, out, inf, cont):
    return a.select("report_date","scenario", F.lit(kind).alias("ratio_type"),
                    hq.alias("hqla"), out.alias("outflows"), inf.alias("inflows_uncapped"),
                    F.least(inf, INFLOW_CAP*out).alias("inflows"), cont.alias("contingent_pledged"))
r = (ratio("Full LCR", F.col("hqla"), F.col("outflows"), F.col("inflows"), F.lit(0.0))
     .unionByName(ratio("Modified LCR", F.col("hqla"), MODIFIED_FACTOR*F.col("outflows"), MODIFIED_FACTOR*F.col("inflows"), F.lit(0.0)))
     .unionByName(ratio("STSCR", F.col("hqla")+F.col("fhlb_capacity"),
                        MODIFIED_FACTOR*(F.col("outflows")-F.coalesce("ncpf_outflow",F.lit(0.0))),
                        MODIFIED_FACTOR*F.col("inflows"), F.coalesce("ncpf_balance",F.lit(0.0)))))
r = (r.withColumn("net_cash_outflows", F.col("outflows")-F.col("inflows")+F.col("contingent_pledged"))
      .withColumn("ratio", F.col("hqla")/F.col("net_cash_outflows"))
      .withColumn("calculated_at", F.current_timestamp()))
r.write.mode("overwrite").option("overwriteSchema","true").saveAsTable(f"{TGT}.stscr_lcr_ratios")
r = spark.table(f"{TGT}.stscr_lcr_ratios")

# COMMAND ----------

# DBTITLE 1,Tie-out to workbook STSCR tab
wb = reduce(lambda x, y: x.unionByName(y), [
    hqla.select("report_date", F.lit(k).alias("ratio_type"), F.col(f"wb_hqla_{s}").alias("wb_hqla"),
                F.col(f"wb_out_{s}").alias("wb_outflows"), F.abs(F.col(f"wb_in_{s}")).alias("wb_inflows"),
                F.col(f"wb_nco_{s}").alias("wb_nco"), F.col(f"wb_ratio_{s}").alias("wb_ratio"))
    for k, s in [("Full LCR","full"), ("Modified LCR","mod"), ("STSCR","stscr")]])
tie = (r.join(wb, ["report_date","ratio_type"], "left")
        .select("report_date","scenario","ratio_type","hqla","wb_hqla","outflows","wb_outflows","inflows","wb_inflows",
                "net_cash_outflows","wb_nco","ratio","wb_ratio",
                (F.col("ratio")-F.col("wb_ratio")).alias("ratio_diff"),
                (F.col("net_cash_outflows")-F.col("wb_nco")).alias("nco_diff_mm"),
                (F.col("hqla")-F.col("wb_hqla")).alias("hqla_diff_mm"))
        # workbook scenario must reproduce the STSCR tab; new_method differences are informational
        .withColumn("status", F.when((F.col("scenario")=="workbook") &
                                     (F.col("ratio_diff").isNull() | F.isnan("ratio_diff") | (F.abs("ratio_diff") > 0.0005)), "FAIL")
                               .when(F.col("scenario")=="workbook", "PASS").otherwise("INFO")))
tie.write.mode("overwrite").option("overwriteSchema","true").saveAsTable(f"{TGT}.stscr_lcr_tieout")

# COMMAND ----------

# DBTITLE 1,Brokered and wholesale compare
cmp = (lines.filter("line_group = 'wholesale'")
        .withColumn("item", F.expr("""CASE
            WHEN line_label LIKE 'Brokered Term NMD%' THEN 'Brokered Term NMD'
            WHEN line_label LIKE 'Brokered NMD%' THEN 'Brokered NMD'
            WHEN line_label LIKE 'Brokered CDs%' THEN 'Brokered CDs'
            WHEN line_label LIKE 'Fed Funds%' THEN 'Fed Funds Purchased'
            WHEN line_label LIKE 'FHLB%' OR line_label LIKE 'Secured Funding - FHLB%' THEN 'FHLB advances'
            WHEN line_label LIKE '%debt%' OR line_label LIKE 'Debt%' THEN 'Debt' END"""))
        .groupBy("report_date","item").pivot("scenario", ["workbook","new_method"])
        .agg(F.sum("balance_mm").alias("balance_mm"), F.sum("outflow_mm").alias("outflow_mm")))
# workbook FHLB and debt lines carry only the <=30d balance; lcr_wholesale_funding carries all maturities
cmp = (cmp.withColumn("balance_diff_mm", F.col("new_method_balance_mm")-F.col("workbook_balance_mm"))
          .withColumn("outflow_diff_mm", F.col("new_method_outflow_mm")-F.col("workbook_outflow_mm")))
cmp.write.mode("overwrite").option("overwriteSchema","true").saveAsTable(f"{TGT}.stscr_lcr_wholesale_compare")

# COMMAND ----------

# DBTITLE 1,Results and tie-out check
display(spark.sql(f"""
  SELECT report_date, ratio_type,
         ROUND(MAX(CASE WHEN scenario='workbook' THEN wb_ratio END), 4) AS workbook_tab,
         ROUND(MAX(CASE WHEN scenario='workbook' THEN ratio END), 4) AS calc_workbook_lines,
         MAX(CASE WHEN scenario='workbook' THEN status END) AS tieout_status,
         ROUND(MAX(CASE WHEN scenario='new_method' THEN ratio END), 4) AS calc_new_method,
         ROUND(MAX(CASE WHEN scenario='new_method' THEN nco_diff_mm END), 1) AS new_method_nco_diff_mm
  FROM {TGT}.stscr_lcr_tieout
  GROUP BY ALL ORDER BY report_date, ratio_type"""))
fails = spark.table(f"{TGT}.stscr_lcr_tieout").filter("status = 'FAIL'").count()
if fails:
    raise Exception(f"{fails} workbook tie-out rows FAIL; see {TGT}.stscr_lcr_tieout")
dbutils.notebook.exit("tie-out PASS")