"""Refresh anonymous LAPD profiles and aggregate counts using the local MySQL client."""
import csv, pathlib, subprocess
root = pathlib.Path(__file__).resolve().parents[1]
client = 'C:/Program Files/MySQL/MySQL Workbench 8.0/mysql.exe'
db = subprocess.Popen([client,'--host=127.0.0.1','--user=root','--default-character-set=utf8mb4','crime_management'], stdin=subprocess.PIPE, encoding='utf8')
def send(sql):
    print(sql,file=db.stdin)
send("""CREATE TEMPORARY TABLE incoming(no varchar(30) PRIMARY KEY, age tinyint unsigned, sex varchar(8), descent varchar(8), area varchar(80), code varchar(40)) COLLATE utf8mb4_0900_ai_ci;
SET SESSION sql_mode='NO_BACKSLASH_ESCAPES,STRICT_ALL_TABLES';""")
def quote(s):
    return "'" + s.strip().replace("'","''") + "'"
batch=[]
def flush():
    if batch:
        send("INSERT INTO incoming VALUES "+",".join(batch)+";")
        batch.clear()
with (root/'data/lapd_2020_2024.csv').open(encoding='utf-8-sig',newline='') as f:
    rows=csv.reader(f)
    next(rows)
    for r in rows:
        if r[2][:4] not in ('2020','2021','2022','2023','2024'): continue
        age=int(r[11] or 0)
        fields=[quote('LAPD:'+r[0]),str(age) if 1<=age<=99 else 'NULL',quote(r[12]),quote(r[13]),quote(r[5]),quote(r[8])]
        batch.append('('+','.join(fields)+')')
        if len(batch)>=3000: flush()
flush()
send((root/'database/app/victims.sql').read_text(encoding='utf-8-sig'))
db.stdin.close()
raise SystemExit(db.wait())

