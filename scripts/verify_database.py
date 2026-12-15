from pathlib import Path
import concurrent.futures
import json
import os
import subprocess
import time
import uuid

ROOT = Path(__file__).resolve().parents[1]
MYSQL = 'C:/Program Files/MySQL/MySQL Workbench 8.0/mysql.exe'
credentials = json.loads((ROOT/'database_accounts.json').read_text(encoding='utf-8'))
results = []

def query(sql, user='root', error=None):
    env = os.environ.copy()
    env.pop('MYSQL_PWD', None)
    if user in credentials:
        env['MYSQL_PWD'] = credentials[user]
    proc = subprocess.run([MYSQL,'--host=127.0.0.1','--port=3306','--user='+user,
                           '--connect-timeout=5','--default-character-set=utf8mb4',
                           '--batch','--skip-column-names','crime_management'],
                          input=sql, text=True, encoding='utf-8', capture_output=True, env=env, timeout=90)
    if error is None:
        if proc.returncode:
            raise AssertionError(proc.stderr)
    elif proc.returncode == 0 or f'ERROR {error} ' not in proc.stderr:
        raise AssertionError(f'Expected error {error}; got {proc.returncode}: {proc.stderr}')
    return proc.stdout.strip()

def check(name, condition=True):
    if not condition:
        raise AssertionError(name)
    results.append(name)
    print('PASS:',name, flush=True)

def main():
    started=time.time()
    for user,count in [('officer_demo',12),('officer_second_demo',8),('manager_demo',16),('technician_demo',0),('public_demo',0)]:
        check(user+' case scope',query('SELECT COUNT(*) FROM v_case_details;',user)==str(count))
    query('SELECT * FROM user_account;','public_demo',1142)
    query('SELECT * FROM person;','officer_demo',1142)
    check('base tables cannot be read by restricted users')
    check('public view exposes aggregate only',query('SELECT SUM(total_cases) FROM v_public_monthly_statistics;','public_demo')=='24')
    check('session variable cannot spoof actor',query("SET @app_user_id=1; SET @user_id=1; SELECT COUNT(*) FROM v_case_details;",'officer_second_demo')=='8')
    d1,d2=query("SELECT district_id FROM district WHERE district_code IN ('DEMO001','DEMO002') ORDER BY district_code;").splitlines()
    own,other=query("SELECT case_id FROM crime_case WHERE case_no IN ('DEMO-2026-001','DEMO-2026-017') ORDER BY case_no;").splitlines()
    second_uid=query("SELECT user_id FROM user_account WHERE user_name='officer_second_demo';")
    second_police=query("SELECT police_id FROM police WHERE user_id="+second_uid)
    query(f"CALL sp_update_case({other},'investigating',NULL,'unauthorized');",'officer_demo',1644)
    query(f"CALL sp_update_case({own},'investigating',NULL,'unauthorized');",'public_demo',1644)
    query(f"CALL sp_update_case({own},'investigating',NULL,'unauthorized');",'technician_demo',1644)
    query(f"CALL sp_assign_case({own},{second_police});",'manager_demo',1644)
    check('cross-district, public and technician writes denied')
    query(f"START TRANSACTION; CALL sp_update_case({own},'closed','2026-12-01','验证修改'); ROLLBACK;",'officer_demo')
    query(f"START TRANSACTION; CALL sp_update_case({own},'closed','2026-12-01','验证修改'); ROLLBACK;",'manager_demo')
    check('officer own case and manager district update')
    query(f"START TRANSACTION; CALL sp_update_case({own},'closed',NULL,'验证非法'); ROLLBACK;",'officer_demo',3819)
    query("START TRANSACTION; INSERT INTO department(department_name,district_id) VALUES('验证',4294967295); ROLLBACK;",error=1452)
    query("START TRANSACTION; INSERT INTO district(district_name,district_code) VALUES('验证','DEMO001'); ROLLBACK;",error=1062)
    query("START TRANSACTION; INSERT INTO person(person_name,birth_date) VALUES('验证','2099-01-01'); ROLLBACK;",error=1644)
    query(f"START TRANSACTION; INSERT INTO analysis_request(user_id,start_time,end_time,request_status) VALUES({second_uid},'2026-01-01','2026-02-01','completed'); ROLLBACK;",error=1644)
    check('foreign keys, uniqueness, dates and report state constraints')
    before=query('SELECT COUNT(*) FROM person; SELECT COUNT(*) FROM audit_log;')
    query(f"CALL sp_add_person({own},'验证回滚',NULL,NULL,NULL,NULL,NULL,'invalid',@person);",'officer_demo',3819)
    check('person and association creation roll back atomically',query('SELECT COUNT(*) FROM person; SELECT COUNT(*) FROM audit_log;')==before)
    query(f"CALL sp_set_account_status({second_uid},'disable');",'technician_demo')
    try:
        check('disabled user loses data access',query('SELECT COUNT(*) FROM v_case_details;','officer_second_demo')=='0')
        query(f"CALL sp_update_case({other},'filed',NULL,'disabled');",'officer_second_demo',1644)
    finally:
        query(f"CALL sp_set_account_status({second_uid},'active');",'technician_demo')
    check('account reactivation restores access',query('SELECT COUNT(*) FROM v_case_details;','officer_second_demo')=='8')
    query(f"CALL sp_assign_role({second_uid},'technician');",'technician_demo')
    try:
        check('role grant takes effect without reconnect configuration',int(query('SELECT COUNT(*) FROM v_audit_log;','officer_second_demo'))>0)
    finally:
        query(f"CALL sp_revoke_role({second_uid},'technician');",'technician_demo')
    check('role revocation takes effect',query('SELECT COUNT(*) FROM v_audit_log;','officer_second_demo')=='0')
    log_before=int(query('SELECT COUNT(*) FROM audit_log;'))
    case_no='TEST-'+uuid.uuid4().hex[:20]
    case=query(f"CALL sp_create_case('{case_no}','测试类型','2026-11-01',{d1},'虚构测试地点','2026-11-02',NULL,'数据库验证',@cid); SELECT @cid;",'officer_demo')
    try:
        person=query(f"CALL sp_add_person({case},'虚构验证人员','2000-01-01',NULL,NULL,NULL,NULL,'witness',@pid); SELECT @pid;",'officer_demo')
        query(f"CALL sp_update_person({person},'虚构验证人员更新',NULL,'虚构地址');",'officer_demo')
        check('person creation and update',query(f'SELECT person_name FROM v_case_person_details WHERE person_id={person};','officer_demo')=='虚构验证人员更新')
        query(f"CALL sp_unlink_person({case},{person});",'officer_demo')
        query(f"CALL sp_link_person({case},{person},'witness',NULL);",'officer_demo',1644)
        query(f"CALL sp_link_person({case},{person},'witness',NULL);")
        check('unlinked person cannot be discovered by ordinary officer')
    finally:
        query(f'CALL sp_delete_case({case});','manager_demo')
        if 'person' in locals(): query(f'DELETE FROM person WHERE person_id={person};')
    check('case delete removes associations transactionally',query(f"SELECT COUNT(*) FROM crime_case WHERE case_no='{case_no}';")=='0')
    check('writes generate automatic audit records',int(query('SELECT COUNT(*) FROM audit_log;'))>log_before)
    query('UPDATE audit_log SET operation_type=operation_type LIMIT 1;',error=1644)
    query('DELETE FROM audit_log LIMIT 1;',error=1644)
    check('audit logs reject update and delete')
    rid=query("CALL sp_request_analysis('2026-09-01','2026-12-01',NULL,NULL,@rid); SELECT @rid;",'manager_demo')
    query(f'CALL sp_generate_report({rid});','officer_demo',1644)
    with concurrent.futures.ThreadPoolExecutor(2) as pool:
        def generate():
            try:
                query(f'CALL sp_generate_report({rid});','manager_demo')
                return 'ok'
            except AssertionError as e:
                if 'Request already processed' not in str(e): raise
                return 'already_processed'
        outcomes=list(pool.map(lambda _:generate(),range(2)))
    check('concurrent report generation produces exactly one report',sorted(outcomes)==['already_processed','ok'])
    check('report result respects manager district scope',query(f"SELECT JSON_EXTRACT(content,'$.total_cases') FROM v_analysis_reports WHERE request_id={rid};",'manager_demo')=='16')
    check('completed status and report committed together',query(f"SELECT CONCAT(r.request_status,':',COUNT(p.report_id)) FROM analysis_request r JOIN analysis_report p ON p.request_id=r.request_id WHERE r.request_id={rid} GROUP BY r.request_status;")=='completed:1')
    query(f"UPDATE analysis_request SET request_status='pending' WHERE request_id={rid};",error=1644)
    query(f"DELETE FROM analysis_report WHERE request_id={rid};",error=1644)
    check('generated reports and completed states protected')
    check('completed requests have no missing reports',query("SELECT COUNT(*) FROM analysis_request r LEFT JOIN analysis_report p ON p.request_id=r.request_id WHERE r.request_status='completed' AND p.report_id IS NULL;")=='0')
    performance=f'''
SET SESSION cte_max_recursion_depth=6000;
START TRANSACTION;
INSERT INTO crime_case(case_no,case_type,case_time,district_id,address,file_time)
WITH RECURSIVE seq AS(SELECT 1 AS n UNION ALL SELECT n+1 FROM seq WHERE n<5000)
SELECT CONCAT('PERF-',n),'性能测试',DATE_ADD('2020-01-01',INTERVAL n HOUR),IF(MOD(n,2)=0,{d1},{d2}),'虚构性能数据',DATE_ADD('2020-01-01',INTERVAL n+1 HOUR) FROM seq;
EXPLAIN ANALYZE SELECT COUNT(*) FROM crime_case FORCE INDEX(idx_case_district_time)
WHERE district_id={d1} AND case_time>='2020-02-01' AND case_time<'2020-02-02';
EXPLAIN ANALYZE SELECT COUNT(*) FROM crime_case IGNORE INDEX(idx_case_district_time,idx_case_time_type)
WHERE district_id={d1} AND case_time>='2020-02-01' AND case_time<'2020-02-02';
ROLLBACK;
'''
    counts_before=query('SELECT COUNT(*) FROM crime_case; SELECT COUNT(*) FROM audit_log;')
    performance_output=query(performance)
    check('5000-row performance fixture rolled back',query('SELECT COUNT(*) FROM crime_case; SELECT COUNT(*) FROM audit_log;')==counts_before)
    (ROOT/'reports/database_performance.txt').write_text(performance_output,encoding='utf-8')
    check('index execution plan inspected','idx_case_district_time' in performance_output and 'Table scan' in performance_output)
    summary=query("SELECT 'tables',COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA='crime_management' AND TABLE_TYPE='BASE TABLE' UNION ALL SELECT 'views',COUNT(*) FROM information_schema.VIEWS WHERE TABLE_SCHEMA='crime_management' UNION ALL SELECT 'procedures',COUNT(*) FROM information_schema.ROUTINES WHERE ROUTINE_SCHEMA='crime_management' AND ROUTINE_TYPE='PROCEDURE' UNION ALL SELECT 'functions',COUNT(*) FROM information_schema.ROUTINES WHERE ROUTINE_SCHEMA='crime_management' AND ROUTINE_TYPE='FUNCTION' UNION ALL SELECT 'triggers',COUNT(*) FROM information_schema.TRIGGERS WHERE TRIGGER_SCHEMA='crime_management';")
    report={'passed':len(results),'checks':results,'duration_seconds':round(time.time()-started,2),'objects':summary,'performance_file':'reports/database_performance.txt'}
    (ROOT/'reports/database_validation.json').write_text(json.dumps(report,ensure_ascii=False,indent=2),encoding='utf-8')
    print(summary,flush=True)
    print('All checks passed:',len(results),flush=True)

if __name__=='__main__':
    main()
