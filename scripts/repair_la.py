import csv,subprocess,pathlib,sys
def sql(q):
 p=subprocess.run(['C:/Program Files/MySQL/MySQL Workbench 8.0/mysql.exe','-h127.0.0.1','-uroot','-BN','--default-character-set=utf8mb4','crime_management'],input=q,encoding='utf8',stdout=subprocess.PIPE,check=True)
 return p.stdout.strip()
def repair():
 for sid,src,start,end in [(2,'LAPD',262141,1267034),(3,'LASD',1310703,2051395)]:
  for a in range(start,end+1,10000):
   w=f'e.source_id={sid} AND e.source_event_id BETWEEN {a} AND {min(end,a+9999)}'
   no=f"concat('{src}:',e.source_case_no)"
   dc=f"concat('{src}-',left(sha2(coalesce(e.source_area,'UNKNOWN'),256),8))"
   q='start transaction;'
   if sid==2:
    q+=f"""update source_crime_event e join import_lapd_clock t on t.dr=e.source_case_no set e.event_time=timestamp(date(e.event_time),t.tm) where {w} and time(e.event_time)<>t.tm;
update crime_case c join source_crime_event e on c.case_no={no} set c.case_time=e.event_time,c.file_time=greatest(e.event_time,coalesce(e.reported_time,e.event_time)) where {w} and c.case_time<>e.event_time and c.case_desc='Imported from LAPD' and c.case_status='filed';"""
   q+=f"""insert into district(district_name,district_code) select distinct concat(s.source_name,' / ',coalesce(e.source_area,'UNKNOWN')),{dc} from source_crime_event e join crime_source s using(source_id) left join district d on d.district_code={dc} where {w} and d.district_id is null;
insert into crime_case(case_no,case_type,case_time,district_id,address,case_status,file_time,case_desc)
select {no},left(coalesce(e.crime_type,'UNKNOWN'),30),e.event_time,d.district_id,left(coalesce(e.address,'UNKNOWN'),200),'filed',greatest(e.event_time,coalesce(e.reported_time,e.event_time)),'Imported from {src}' from source_crime_event e join district d on d.district_code={dc} left join crime_case c on c.case_no={no} where {w} and c.case_id is null;
insert into case_source_link(case_id,source_event_id) select c.case_id,e.source_event_id from source_crime_event e join crime_case c on c.case_no={no} left join case_source_link l using(case_id,source_event_id) where {w} and l.case_id is null;
commit;"""
   sql(q)
   print(src,a,flush=True)
if __name__=='__main__':
 if 'resume' not in sys.argv:
  sql('create table if not exists import_lapd_clock(dr varchar(40) primary key,tm time not null) default charset=utf8mb4 collate=utf8mb4_0900_ai_ci')
  rows=[]
  def push():
   sql('insert into import_lapd_clock values '+','.join(rows)+' on duplicate key update tm=values(tm);')
   rows.clear()
  with open('data/lapd_2020_2024.csv',encoding='utf-8-sig',newline='') as f:
   for r in csv.DictReader(f):
    k,t=r['DR_NO'],r['TIME OCC'].zfill(4)
    assert k.isdecimal() and t.isdecimal() and int(t[:2])<24 and int(t[2:])<60,(k,t)
    rows.append(f"('{k}','{t[:2]}:{t[2:]}:00')")
    if len(rows)==20000: push()
   if rows:push()
 assert sql('select count(*) from import_lapd_clock')=='1004894'
 repair()
