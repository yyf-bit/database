from pathlib import Path
import json
import os
import subprocess

ROOT=Path(__file__).resolve().parents[2]
MYSQL='C:/Program Files/MySQL/MySQL Workbench 8.0/mysql.exe'
accounts=json.JSONDecoder().raw_decode((ROOT/'database_accounts.json').read_text(encoding='utf-8-sig').lstrip())[0]
checks=[]
def query(sql,user='root',error=None):
    env=os.environ.copy();env.pop('MYSQL_PWD',None)
    if user in accounts:env['MYSQL_PWD']=accounts[user]
    r=subprocess.run([MYSQL,'--host=127.0.0.1','--port=3306','--user='+user,'--default-character-set=utf8mb4','--batch','--skip-column-names','crime_management'],input=sql,text=True,encoding='utf-8',capture_output=True,env=env,timeout=15)
    if error is None:
        if r.returncode:raise AssertionError(r.stderr)
    elif r.returncode==0 or error not in r.stderr:raise AssertionError(r.stderr)
    return r.stdout.strip()
def passed(name):checks.append(name);print('PASS:',name,flush=True)

before=query('SELECT case_id,case_no,case_status,close_time,lead_police_id,case_desc FROM crime_case ORDER BY case_id; SELECT COUNT(*) FROM audit_log;')
closed=query("SELECT case_id FROM crime_case WHERE case_no='DEMO-2026-011';")
manager=query("SELECT police_id FROM police p JOIN user_account u ON u.user_id=p.user_id WHERE u.user_name='manager_demo';")
query(f"CALL sp_update_case({closed},'investigating',NULL,'must fail');",'officer_demo','Closed cases are read-only')
passed('stored procedure rejects reopening a closed case')
query(f"CALL sp_assign_case({closed},{manager});",'manager_demo','Closed cases cannot be reassigned')
passed('stored procedure rejects assigning a closed case')
query(f"START TRANSACTION; UPDATE crime_case SET case_desc='must fail' WHERE case_id={closed}; ROLLBACK;",error='Closed cases are read-only')
passed('database trigger rejects direct SQL modification by root')
query(f"START TRANSACTION; UPDATE crime_case SET lead_police_id={manager} WHERE case_id={closed}; ROLLBACK;",error='Closed cases are read-only')
passed('database trigger rejects direct SQL reassignment by root')
query("START TRANSACTION; SET @cid=(SELECT case_id FROM v_case_details WHERE case_no='DEMO-2026-001'); CALL sp_update_case(@cid,'closed','2026-12-01','closing is allowed'); SELECT case_status FROM v_case_details WHERE case_id=@cid; ROLLBACK;",'officer_demo')
passed('an open case can still be closed; test transaction rolled back')
query("START TRANSACTION; SET @cid=(SELECT case_id FROM v_case_details WHERE case_no='DEMO-2026-001'); CALL sp_assign_case(@cid,"+manager+"); ROLLBACK;",'manager_demo')
passed('investigating cases can still be assigned; transaction rolled back')
after=query('SELECT case_id,case_no,case_status,close_time,lead_police_id,case_desc FROM crime_case ORDER BY case_id; SELECT COUNT(*) FROM audit_log;')
assert before==after,'Regression tests changed stored case data or audit counts'
passed('all original case values and audit counts unchanged')
(ROOT/'crime_demo/closed-case-tests.json').write_text(json.dumps({'passed':len(checks),'checks':checks},ensure_ascii=False,indent=2),encoding='utf-8')
