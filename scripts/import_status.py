from sync_la import mysql
from pathlib import Path
import subprocess,json
def run(s):subprocess.run(mysql,input=s.encode(),check=True)
pairs=json.loads(Path('database/reference/status_counts.json').read_text())
names={'IC':'继续调查','AA':'成年人被捕','JA':'未成年人被捕','AO':'成年人其他处理','JO':'未成年人其他处理','CC':'未知','':'未知'}
ids={code:i for i,(code,desc,n) in enumerate(pairs,1)}
assert len(ids)==len(pairs)==7
sql="""USE crime_management;
CREATE TABLE source_status_dict(status_id TINYINT UNSIGNED PRIMARY KEY,source_code VARCHAR(5) NOT NULL,source_status_code VARCHAR(10),source_status_desc VARCHAR(40),source_status_cn VARCHAR(40) NOT NULL,UNIQUE(source_code,source_status_code)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
INSERT INTO source_status_dict VALUES """+','.join(f"({ids[k]},'LAPD','{k}','{d}','{names[k]}')" for k,d,n in pairs)+""",(8,'LASD',NULL,NULL,'未提供');
CREATE TABLE source_event_status(source_event_id BIGINT UNSIGNED PRIMARY KEY,status_id TINYINT UNSIGNED NOT NULL,case_year SMALLINT NOT NULL,KEY ix_status_year(status_id,case_year),FOREIGN KEY(source_event_id) REFERENCES source_crime_event(source_event_id),FOREIGN KEY(status_id) REFERENCES source_status_dict(status_id)) ENGINE=InnoDB;
"""
Path('database/app/status_schema.sql').write_text(sql,encoding='utf8')
run(sql)
p=subprocess.Popen(mysql,stdin=subprocess.PIPE)
a=[]
for i,line in enumerate(open('crime_demo/build/status_rows.tsv'),1):
 eid,year,k=line.rstrip('\r\n').split('\t')
 assert eid.isdigit() and year.isdigit()
 a.append(f'({eid},{ids[k]},{year})')
 if len(a)==10000 or i==1004894:
  p.stdin.write(('insert into source_event_status values '+','.join(a)+';\n').encode())
  a=[]
p.stdin.close()
assert p.wait()==0 and i==1004894 and not a
print('LAPD done',flush=True)
run("""INSERT INTO source_event_status SELECT source_event_id,8,YEAR(event_time) FROM source_crime_event WHERE source_id=(SELECT source_id FROM crime_source WHERE source_code='LASD') ORDER BY source_event_id;
SELECT status_id,count(*) FROM source_event_status GROUP BY status_id;""")
