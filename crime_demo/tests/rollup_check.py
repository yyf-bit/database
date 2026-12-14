import integration as t,sys,time
t.BASE='http://127.0.0.1:'+sys.argv[1]
client=t.Client()
client.login('public_demo')
for path in ['','/districts','/overview','/sources','/yearly','/types','/details?month=2024-12&page=1']:
 start=time.perf_counter()
 rows=client.request('/api/statistics'+path)
 total=sum(int(r['total_cases']) for r in rows)
 print(path,len(rows),total,round(1000*(time.perf_counter()-start),1),'ms',flush=True)
 if path.startswith('/details'):assert len(rows)==51
 else:assert total==1741677
 if path=='/sources':assert {r['source_code']:int(r['total_cases']) for r in rows}=={'LAPD':1004894,'LASD':736783}
