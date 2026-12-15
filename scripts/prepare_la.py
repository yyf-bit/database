import csv,collections,glob
with open('lapd_hours.sql','w') as f:
 print('create temporary table hours_la(n varchar(40) primary key, t int);',file=f)
 a=[];bad=collections.Counter()
 r=csv.reader(open('data/lapd_2020_2024.csv',encoding='utf-8-sig'));next(r)
 for row in r:
  n,t=row[0],row[3];assert n.isdigit()
  if not t.isdigit() or int(t)>=2400 or int(t)%100>=60: bad[t]+=1;continue
  a.append("('%s',%d)"%(n,int(t)//100*60+int(t)%100))
  if len(a)==5000:print('insert into hours_la values '+','.join(a)+';',file=f);a=[]
 if a:print('insert into hours_la values '+','.join(a)+';',file=f)
 print(bad,flush=True)
ids=set();c=collections.Counter()
for path in sorted(glob.glob('data/lasd*.csv')):
 r=csv.reader(open(path,encoding='utf-8-sig'));next(r)
 for row in r:
  y=row[1][6:10]
  if '2020'<=y<='2024':
   k=row[10] or row[0]
   if k not in ids:c[y]+=1
   ids.add(k)
print(len(ids),c)
