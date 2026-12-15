from pathlib import Path
import json
import os
import socket
import shutil
import subprocess
import time
import tempfile

ROOT=Path(__file__).resolve().parents[1]
BIN=Path('E:/MySQL/Server/bin')
MYSQL=Path('C:/Program Files/MySQL/MySQL Workbench 8.0/mysql.exe')
DATA=Path(tempfile.gettempdir())/'crime_restore_validation_01a1da03'
PORT=33079

def mysql(text, port, user='root', password=None):
    env=os.environ.copy()
    env.pop('MYSQL_PWD',None)
    if password: env['MYSQL_PWD']=password
    p=subprocess.run([str(MYSQL),'--host=127.0.0.1',f'--port={port}',f'--user={user}',
                      '--default-character-set=utf8mb4','--batch','--skip-column-names'],
                     input=text,text=True,encoding='utf-8',capture_output=True,env=env,timeout=120)
    if p.returncode: raise RuntimeError(p.stderr)
    return p.stdout.strip()

def main():
    if DATA.resolve().parent != Path(tempfile.gettempdir()).resolve() or DATA.name!='crime_restore_validation_01a1da03': raise RuntimeError('Unsafe restore path')
    with socket.socket() as sock:
        if sock.connect_ex(('127.0.0.1',PORT))==0: raise RuntimeError('Restore port is already occupied')
    if not DATA.exists():
        DATA.mkdir()
        init=subprocess.run([str(BIN/'mysqld.exe'),'--no-defaults','--initialize-insecure',
                             '--basedir=E:/MySQL/Server',f'--datadir={DATA}','--innodb-buffer-pool-size=64M'],
                            capture_output=True,text=True,encoding='utf-8',timeout=120)
        if init.returncode: raise RuntimeError(init.stderr)
    elif not (DATA/'auto.cnf').exists():
        raise RuntimeError('Unexpected temporary data directory')
    log=(ROOT/'restore_server.log').open('w',encoding='utf-8')
    server=subprocess.Popen([str(BIN/'mysqld.exe'),'--no-defaults','--standalone','--console','--basedir=E:/MySQL/Server',
                             f'--datadir={DATA}',f'--port={PORT}','--bind-address=127.0.0.1',
                             '--mysqlx=OFF','--skip-log-bin','--innodb-buffer-pool-size=64M'],
                            stdout=log,stderr=log,creationflags=subprocess.CREATE_NO_WINDOW)
    try:
        for _ in range(120):
            if server.poll() is not None: raise RuntimeError(f'Restore server exited ({server.returncode}); see restore_server.log')
            try:
                mysql('SELECT 1;',PORT)
                break
            except RuntimeError:
                time.sleep(.5)
        else: raise RuntimeError('Restore server did not start')
        mysql((ROOT/'database/core/crime.sql').read_text(encoding='utf-8-sig'),PORT)
        assert mysql('USE crime_management; SELECT COUNT(*) FROM crime_case;',PORT)=='24','Fresh installation failed'
        print('PASS: complete SQL installs successfully into an empty MySQL instance',flush=True)
        mysql((ROOT/'database/core/crime_management_backup.sql').read_text(encoding='utf-8-sig'),PORT)
        mysql((ROOT/'database/core/database_access.sql').read_text(encoding='utf-8-sig'),PORT)
        schema_check="SELECT TABLE_NAME,TABLE_TYPE FROM information_schema.TABLES WHERE TABLE_SCHEMA='crime_management' ORDER BY TABLE_NAME; SELECT ROUTINE_NAME,ROUTINE_TYPE FROM information_schema.ROUTINES WHERE ROUTINE_SCHEMA='crime_management' ORDER BY ROUTINE_NAME; SELECT TRIGGER_NAME FROM information_schema.TRIGGERS WHERE TRIGGER_SCHEMA='crime_management' ORDER BY TRIGGER_NAME;"
        assert mysql(schema_check,3306)==mysql(schema_check,PORT),'Restored object names differ'
        table_names=mysql("SELECT TABLE_NAME FROM information_schema.TABLES WHERE TABLE_SCHEMA='crime_management' AND TABLE_TYPE='BASE TABLE' ORDER BY TABLE_NAME;",3306).splitlines()
        count_check='USE crime_management; '+''.join(f"SELECT '{table}',COUNT(*) FROM `{table}`;" for table in table_names)
        assert mysql(count_check,3306)==mysql(count_check,PORT),'Restored row counts differ'
        creds=json.loads((ROOT/'database_accounts.json').read_text(encoding='utf-8'))
        for user,expected in [('officer_demo','12'),('manager_demo','16'),('technician_demo','0'),('public_demo','0')]:
            assert mysql('USE crime_management; SELECT COUNT(*) FROM v_case_details;',PORT,user,creds[user])==expected
        mysql("USE crime_management; START TRANSACTION; SET @restore_case=(SELECT case_id FROM v_case_details WHERE case_status<>'closed' LIMIT 1); CALL sp_update_case(@restore_case,'closed','2026-12-01','恢复验证'); ROLLBACK;",PORT,'officer_demo',creds['officer_demo'])
        (ROOT/'reports/database_restore_validation.json').write_text(json.dumps({'passed':True,'schema':'crime_management','isolated_port':PORT,'checks':['fresh installation','table/view/routine/trigger names','all table row counts','restored account roles and data scope','restored business procedure and audit trigger']},ensure_ascii=False,indent=2),encoding='utf-8')
        print('PASS: backup restored in isolated MySQL; all object names and row counts match; roles and business operations work',flush=True)
    finally:
        try:
            mysql('SHUTDOWN;',PORT)
        except Exception:
            server.terminate()
        try:
            server.wait(timeout=30)
        except subprocess.TimeoutExpired:
            server.kill()
            server.wait()
        log.close()
    if DATA.resolve().parent != Path(tempfile.gettempdir()).resolve() or DATA.name!='crime_restore_validation_01a1da03':
        raise RuntimeError('Unsafe temporary directory path')
    shutil.rmtree(DATA)
    previous=ROOT/'.restore_validation'
    if previous.resolve().parent==ROOT.resolve() and (previous/'auto.cnf').is_file():
        shutil.rmtree(previous)

if __name__=='__main__': main()
