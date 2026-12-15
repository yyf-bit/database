import csv,glob,json,collections
from pathlib import Path
types={};counts=collections.Counter()
with open('crime_keys.tsv','w',encoding='utf8') as out:
 for lap in (True,False):
  seen=set()
  for path in sorted(glob.glob('data/lapd*' if lap else 'data/lasd*')):
   f=csv.reader(open(path,encoding='utf-8-sig'));head=next(f)
   for r in f:
    if not lap and not '2020'<=r[1][6:10]<='2024':continue
    if not lap and len(r)!=19:
     assert r[0] in ('20569852','20538423')
     r=r[:6]+['','']+r[-11:]
    no=r[0] if lap else r[10] or r[0]
    if no in seen:continue
    seen.add(no)
    key=('LAPD',r[8],r[9],'',r[7]) if lap else ('LASD',r[4],r[5],r[3],r[18] if r[18] in ('1','2') else '')
    i=types.setdefault(key,len(types)+1);counts[i]+=1
    print(key[0],no,i,sep='\t',file=out)
  print(len(seen),len(types),flush=True)
  Path('database/reference/crime_labels.json').write_text(json.dumps([[i,*k,counts[i]] for k,i in types.items()],ensure_ascii=False),encoding='utf8')
