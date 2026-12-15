import csv,collections,subprocess,json
from sync_la import mysql
from pathlib import Path
values={};counts=collections.Counter()
with open('data/lapd_2020_2024.csv',encoding='utf-8-sig',newline='') as f:
 for r in csv.DictReader(f):
  key=r['DR_NO']; pair=(r['Status'],r['Status Desc'])
  assert key not in values
  values[key]=pair; counts[pair]+=1
print(counts,flush=True)
Path('database/reference/status_counts.json').write_text(json.dumps([[*k,v] for k,v in counts.items()]))
assert len(values)==1004894
p=subprocess.Popen(mysql+['-BNq','-e',"SELECT source_event_id,source_case_no,YEAR(event_time) FROM source_crime_event WHERE source_id=(SELECT source_id FROM crime_source WHERE source_code='LAPD') ORDER BY source_event_id"],stdout=subprocess.PIPE)
with open('crime_demo/build/status_rows.tsv','w') as out:
 for line in p.stdout:
  eid,no,y=line.decode().strip().split('\t')
  code,desc=values.pop(no)
  print(eid,y,code,sep='\t',file=out)
assert not values and p.wait()==0
