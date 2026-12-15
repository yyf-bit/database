from pathlib import Path
import subprocess
from verify_database import query
from verify_restore import main as verify_restore

ROOT=Path(__file__).resolve().parents[1]
tables=query("SELECT TABLE_NAME FROM information_schema.TABLES WHERE TABLE_SCHEMA='crime_management' AND TABLE_TYPE='BASE TABLE' ORDER BY TABLE_NAME;").splitlines()
counts=';'.join('SELECT COUNT(*) FROM '+t for t in tables)+';'
before=query(counts)
text=Path('E:/26_full/数据库/crime.sql').read_text(encoding='utf-8')
query(text)
assert before==query(counts),'Repeated deployment changed row counts'
print('PASS: repeated complete deployment preserves every table row count',flush=True)
(ROOT/'database/core/crime.sql').write_text(text,encoding='utf-8')
dump=subprocess.run(['C:/Program Files/MySQL/MySQL Workbench 8.0/mysqldump.exe',
    '--host=127.0.0.1','--port=3306','--user=root','--skip-password',
    '--default-character-set=utf8mb4','--single-transaction','--routines','--triggers','--events',
    '--no-tablespaces','--set-gtid-purged=OFF','--databases','crime_management',
    '--result-file='+str(ROOT/'database/core/crime_management_backup.sql')],capture_output=True,text=True,encoding='utf-8')
if dump.returncode: raise RuntimeError(dump.stderr)
verify_restore()
