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

# DBTITLE 1,Run extract
log = run_extract(fn)
log_df = spark.createDataFrame(log, "report_date date, source_file string, workbook_asof_date date, status string, rows_loaded long, error string") if log else None
if log_df is not None:
    display(log_df)
else:
    print("No eligible files found.")
failed = [l for l in log if l[3] == "FAILED"]
if failed:
    raise Exception(f"{len(failed)} file(s) failed: " + "; ".join(f"{l[1]}: {l[5]}" for l in failed))

# COMMAND ----------

# DBTITLE 1,Return log
import json
dbutils.notebook.exit(json.dumps([[str(x) for x in l] for l in log]))