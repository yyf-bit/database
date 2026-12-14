import integration as t,sys,time
t.BASE='http://127.0.0.1:'+sys.argv[1]
for u,total,region,other in [('officer_demo',1004894,'LAPD',2839502),('manager_demo',1741677,'',0),('officer_second_demo',736783,'LASD',3735395)]:
 c=t.Client();c.login(u)
 def get(path):
  a=time.monotonic()
  r=c.request('/api/'+path)
  print(u,path,len(r),round(time.monotonic()-a,3),flush=True)
  return r
 counts=get('case-counts')[0];print(counts,flush=True)
 assert int(counts['total'])==total
 rows=get('cases?page=1')
 assert len(rows)==51 and all(r['case_no'].startswith(region) for r in rows)
 assert get('cases?page=2')[0]['case_id']==rows[50]['case_id']
 assert get('case-detail?case_id='+rows[0]['case_id'])[0]['case_no']==rows[0]['case_no']
 assert get('cases?mode=number&q='+rows[0]['case_no'])[0]['case_id']==rows[0]['case_id']
 if other:
  c.request('/api/case-detail?case_id='+str(other),expected=404)
  assert not get('cases?region='+('LAPD' if region=='LASD' else 'LASD')+'&mode=number&q='+rows[0]['case_no'])
 else:
  assert len(get('assignment-targets'))==2
  assert get('cases?region=LAPD')[0]['region_code']=='LAPD'
