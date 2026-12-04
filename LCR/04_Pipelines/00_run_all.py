# Databricks notebook source
# /// script
# [tool.databricks.environment]
# environment_version = "6"
# ///
# DBTITLE 1,Overview
# MAGIC %md
# MAGIC # LCR pipeline: run all
# MAGIC
# MAGIC Runs `01_extract`, `02_formula_audit` and `03_lcr_calc` in order. See `../00_LCR/00_README` for the folder map.
# MAGIC
# MAGIC Orchestrator for the file-arrival job. Reads `STSCR_MMDDYY[_V2].xlsb` from `/Volumes/finance/staging/imports/incoming`; one file per date (`_V2` wins, then the latest modified); `report_date` comes from the file name.
# MAGIC
# MAGIC Loads `finance.preproc.stscr_raw_*`, `stscr_quality_checks`, `stscr_load_log` and `stscr_formula_audit`.
# MAGIC
# MAGIC Cleaning rules:
# MAGIC * Percent points to decimals for pledged `couponrate` and PNFP `percent_pledged`.
# MAGIC * Inventory tabs stop at the first blank row, so recon/total blocks are dropped.
# MAGIC * CUSIPs that Excel converted to numbers are repaired.
# MAGIC * Any non-ID amount at or above 100B fails the check, since only deposits should be that large.

# COMMAND ----------

# DBTITLE 1,File name parameter
dbutils.widgets.text("file_name", "")   # blank = all eligible files
fn_or_blank = dbutils.widgets.get("file_name").strip()

# COMMAND ----------

# DBTITLE 1,Run extract, formula audit and LCR calc
extract_result = dbutils.notebook.run("./01_extract", 3600, {"file_name": fn_or_blank})
print("extract:", extract_result)
audit_result = dbutils.notebook.run("./02_formula_audit", 3600, {"file_name": fn_or_blank})
print("formula audit:", audit_result)
# calc always rebuilds all dates (small tables); fails the run if the workbook tie-out fails
calc_result = dbutils.notebook.run("./03_lcr_calc", 3600, {})
print("lcr calc:", calc_result)

# COMMAND ----------

# DBTITLE 1,Latest load log
display(spark.sql("""
  SELECT report_date, source_file, workbook_asof_date, status, rows_loaded, error, loaded_at
  FROM finance.preproc.stscr_load_log
  QUALIFY ROW_NUMBER() OVER (PARTITION BY report_date ORDER BY loaded_at DESC) = 1
  ORDER BY report_date
"""))

# COMMAND ----------

# DBTITLE 1,FAIL and WARN checks
# Expected right now: one WARN for 2026-11-30 (STSCR_113026 is a placeholder copy of October, workbook as-of 10/31)
display(spark.sql("""
  SELECT report_date, source_file, check_name, target, status, detail
  FROM finance.preproc.stscr_quality_checks
  WHERE status IN ('FAIL', 'WARN')
  ORDER BY report_date, status, check_name
"""))

# COMMAND ----------

# DBTITLE 1,Row counts by table and date
display(spark.sql("""
  SELECT target, report_date, CAST(detail AS BIGINT) AS row_count
  FROM finance.preproc.stscr_quality_checks
  WHERE check_name = 'row_count'
""").groupBy("target").pivot("report_date").sum("row_count").orderBy("target"))

# COMMAND ----------

# DBTITLE 1,Formula audit summary
display(spark.sql("""
  SELECT report_date, COUNT(*) AS formula_cells,
         SUM(CAST(scales_by_1e6 AS INT)) AS scales_by_1e6,
         SUM(CAST(has_100_or_10000 AS INT)) AS has_100_or_10000
  FROM finance.preproc.stscr_formula_audit
  GROUP BY report_date
  ORDER BY report_date
"""))

# COMMAND ----------

# DBTITLE 1,LCR tie-out
# Full LCR / Modified LCR / STSCR: workbook tab vs calc from workbook lines (must PASS) vs new method
display(spark.sql("""
  SELECT report_date, ratio_type,
         ROUND(MAX(CASE WHEN scenario='workbook' THEN wb_ratio END), 4) AS workbook_tab,
         ROUND(MAX(CASE WHEN scenario='workbook' THEN ratio END), 4) AS calc_workbook_lines,
         MAX(CASE WHEN scenario='workbook' THEN status END) AS tieout_status,
         ROUND(MAX(CASE WHEN scenario='new_method' THEN ratio END), 4) AS calc_new_method,
         ROUND(MAX(CASE WHEN scenario='new_method' THEN nco_diff_mm END), 1) AS new_method_nco_diff_mm
  FROM finance.preproc.stscr_lcr_tieout
  GROUP BY ALL ORDER BY report_date, ratio_type"""))