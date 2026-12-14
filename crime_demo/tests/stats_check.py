import integration as t,subprocess,time,collections,csv
t.BASE='http://127.0.0.1:8096'
with subprocess.Popen([str(t.ROOT/'bin/crime_demo.exe'),'8096'],cwd=t.ROOT) as p:
 try:
  time.sleep(2)
  client=t.Client()
  client.login('public_demo')
  def get(path):
   now=time.time(); r=client.request('/api/'+path); print(path,len(r),round(time.time()-now,2),flush=True);return r
  rows=get('statistics'); totals=collections.Counter()
  for r in rows:totals[r['source_code'],r['case_month'][:4]]+=int(r['total_cases'])
  with open(t.ROOT.parent/'la_validation.tsv') as f:
   for row in list(csv.DictReader(f,delimiter='\t'))[:10]:assert totals[row['source_code'],row['yr']]==int(row['events'])
  print(totals,flush=True)
  assert sum(totals.values())==sum(int(r['total_cases']) for r in get('statistics/districts'))==1741677
  a,b=[get('statistics/details?month=2024-12&page='+str(n)) for n in (1,2)]
  assert a[50]==b[0]
  client=t.Client();client.login('manager_demo');print(get('case-counts'));print(len(get('source-cases')))
 finally:p.terminate()
