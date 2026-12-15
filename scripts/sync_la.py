import subprocess
mysql=['C:/Program Files/MySQL/MySQL Workbench 8.0/mysql.exe','--host=127.0.0.1','-uroot','--default-character-set=utf8mb4','-n','crime_management']
cleanup="""
start transaction;
delete l from case_source_link l join crime_case c using(case_id) where c.case_no like 'CHI:%' or c.case_time<'2020-01-01' or c.case_time>='2025-01-01';
delete p from case_person p join crime_case c using(case_id) where c.case_no like 'DEMO-2026-%';
delete from crime_case where case_no like 'CHI:%' or case_no like 'DEMO-2026-%' or (case_no like 'LASD:%' and (case_time<'2020-01-01' or case_time>='2025-01-01'));
delete from district where district_code like 'CHI-%';
commit;
"""
for n in range(1,253219,20000):
 cleanup+=f"delete from source_crime_event where source_id=1 and source_event_id between {n} and {n+19999};\n"
cleanup+="""
delete from source_crime_event where source_id=3 and (event_time<'2020-01-01' or event_time>='2025-01-01');
delete from crime_source where source_code='CHI';
drop table if exists stg_chicago;
select 'cleaned',count(*) from source_crime_event;
"""
def sync():
 for sid,code in [(3,'LASD'),(2,'LAPD')]:
  for n in range(1310703 if sid==3 else 262141,2051396 if sid==3 else 1267035,20000):
   cond=f"e.source_id={sid} and e.source_event_id between {n} and {n+19999}"
   join=f"crime_case c on c.case_no=concat('{code}:',e.source_case_no)"
   yield f"""
start transaction;
update source_crime_event e join {join} set c.case_time=e.event_time,c.file_time=greatest(coalesce(e.reported_time,e.event_time),e.event_time) where {cond} and c.case_time<>e.event_time;
insert into crime_case(case_no,case_type,case_time,district_id,address,case_status,file_time,case_desc)
select concat('{code}:',e.source_case_no),left(coalesce(nullif(trim(e.crime_type),''),'UNKNOWN'),30),e.event_time,d.district_id,left(coalesce(nullif(trim(e.address),''),'UNKNOWN'),200),'filed',greatest(coalesce(e.reported_time,e.event_time),e.event_time),'Imported from {code}'
from source_crime_event e join district d on d.district_code=concat('{code}-',left(sha2(coalesce(e.source_area,'UNKNOWN'),256),8)) left join {join} where {cond} and c.case_id is null;
insert into case_source_link(case_id,source_event_id)
select c.case_id,e.source_event_id from source_crime_event e join {join} left join case_source_link l on l.source_event_id=e.source_event_id and l.case_id=c.case_id where {cond} and l.case_id is null;
commit;
select '{code}',{n},now();
"""
if __name__=='__main__':
 import sys
 sql=cleanup if sys.argv[1]=='clean' else ''.join(sync())
 subprocess.run(mysql,input=sql.encode(),check=True)
