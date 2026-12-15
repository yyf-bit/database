from sync_la import mysql
from pathlib import Path
import subprocess,json,collections,csv
def read(sql):
 p=subprocess.Popen(mysql+['-BNqr','-e',sql],stdout=subprocess.PIPE)
 for line in p.stdout:yield line.decode('utf8').rstrip('\r\n').split('\t')
 assert p.wait()==0
labels=json.loads(Path('database/reference/crime_labels.json').read_text(encoding='utf8'))
raw={str(i):(s,k,v,g,p or '2') for i,s,k,v,g,p,n in labels}
expected={}
for line in open('crime_keys.tsv'):
 s,no,i=line.strip().split('\t')
 expected[s+no]=raw[i]
mapped={int(i):(s,k,v,g,c) for i,s,k,v,g,c in read("SELECT mapping_id,source_code,source_crime_code,source_crime_desc,coalesce(source_category,''),category_id FROM crime_type_mapping")}
counts=collections.Counter();errors=collections.Counter();num=0
for s,no,i,k,v,g,p,tm,typ in read("""SELECT if(e.source_id=2,'LAPD','LASD'),e.source_case_no,o.mapping_id,o.offense_code,o.offense_desc,coalesce(o.offense_type,''),o.part_category,o.event_at=e.event_time,if(e.source_id=2,e.crime_type,substring(e.crime_type,length(o.offense_type)+4)) FROM source_crime_event e FORCE INDEX(PRIMARY) STRAIGHT_JOIN source_crime_offense o FORCE INDEX(uq_event_offense) USING(source_event_id) ORDER BY e.source_event_id"""):
 num+=1
 if expected.pop(s+no,None)!=(s,k,v,g,p):errors['csv']+=1
 if mapped[int(i)][:4]!=(s,k,v,g):errors['dictionary']+=1
 if tm!='1':errors['time']+=1
 if typ!=v:errors['old_description']+=1
 counts[int(i)]+=1
 if num%500000==0: print(num,dict(errors),flush=True)
agg={int(i):int(n) for i,n in read('select mapping_id,sum(total_cases) from stat_category group by mapping_id')}
summary=dict(total=num,missing=len(expected),differences=errors,matched_stats=counts==agg,unique_labels=len(counts),by_category=list(read('select category_code,category_name,sum(total_cases) from v_category_stats group by category_code,category_name order by category_code')))
Path('reports/category_validation.json').write_text(json.dumps(summary,indent=2,ensure_ascii=False),encoding='utf8')
print(summary)
assert num==1741677 and not expected and not errors and counts==agg
