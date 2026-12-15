from sync_la import mysql
import json,subprocess,collections
from pathlib import Path
def q(s):return "X'"+s.encode().hex()+"'"
def run(s):
 subprocess.run(mysql,input=s.encode(),check=True)
if __name__=='__main__':
 types=json.loads(Path('database/reference/crime_labels.json').read_text(encoding='utf8'))
 mapping={};items={}
 for i,src,k,v,g,p,n in types:
  mid=mapping.setdefault((src,k,v,g),i)
  items[str(i)]=f"{q(k)},{q(g) if g else 'NULL'},{q(v)},{mid},{p or 'NULL'}"
 keys={}
 for line in open('crime_keys.tsv'):
  src,no,i=line.strip().split('\t'); keys[src+no]=items[i]
 assert len(keys)==1741677 and len(mapping)==396
 sql="""CREATE TABLE crime_type_mapping(mapping_id SMALLINT UNSIGNED PRIMARY KEY, source_code varchar(5) not null, source_crime_code varchar(40) not null,source_crime_desc varchar(255) not null,source_category varchar(120),unique(source_code,source_crime_code,source_crime_desc)) ENGINE=InnoDB;
 INSERT INTO crime_type_mapping VALUES """+','.join(f"({i},{q(s)},{q(k)},{q(v)},{q(g) if g else 'NULL'})" for (s,k,v,g),i in mapping.items())+""";
 ALTER TABLE source_crime_offense ADD mapping_id SMALLINT UNSIGNED, ADD part_category TINYINT, ADD event_at DATETIME,ADD INDEX ix_map_time(mapping_id,event_at,source_event_id), ADD CONSTRAINT fk_offense_mapping FOREIGN KEY(mapping_id) REFERENCES crime_type_mapping(mapping_id);
 """
 Path('database/app/offense_schema.sql').write_text(sql)
 run(sql)
 proc=subprocess.Popen(mysql,stdin=subprocess.PIPE)
 batch=[];prev=0
 for idx,line in enumerate(open('event_keys.tsv'),1):
  eid,src,no,t=line.strip().split('\t')
  assert int(eid)>prev and len(t)==14 and t.isdigit()
  prev=int(eid)
  batch.append(f"({eid},{keys.pop(src+no)},'{t}')")
  if len(batch)==5000 or idx==1741677:
   proc.stdin.write(('INSERT INTO source_crime_offense(source_event_id,offense_code,offense_type,offense_desc,mapping_id,part_category,event_at) VALUES '+','.join(batch)+';\n').encode())
   batch=[]
   if idx%100000==0:print(idx,flush=True)
 proc.stdin.close()
 assert proc.wait()==0 and not keys and not batch
 print(idx,flush=True)
