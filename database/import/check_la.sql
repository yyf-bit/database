select source_code,year(event_time) yr,count(*) events,
sum(c.case_id is null) missing_case,
sum(not(c.case_time<=>e.event_time)) wrong_time,
sum(l.case_id is null) missing_link,
sum(not(d.district_code<=>concat(s.source_code,'-',left(sha2(coalesce(e.source_area,'UNKNOWN'),256),8)))) wrong_area,
sum(not(c.case_type<=>left(coalesce(nullif(trim(e.crime_type),''),'UNKNOWN'),30))) wrong_type,
sum(not(trim(c.address)<=>trim(left(coalesce(nullif(trim(e.address),''),'UNKNOWN'),200)))) wrong_address
from source_crime_event e join crime_source s using(source_id)
left join crime_case c on c.case_no=concat(s.source_code,':',e.source_case_no)
left join district d on d.district_id=c.district_id
left join case_source_link l on l.case_id=c.case_id and l.source_event_id=e.source_event_id and l.link_type='primary'
group by source_code,yr order by source_code,yr;
select count(*) cases_total,min(case_time),max(case_time) from crime_case;
select count(*) links_total from case_source_link;
select count(*) visible_records from v_source_case_search;
select source_code from crime_source;
select count(*) missing_lapd_rows from stg_lapd t left join source_crime_event e on e.source_id=2 and e.source_case_no=t.dr_no where e.source_event_id is null or not(e.event_time<=>t.date_occ);
select count(*) missing_lasd_rows from stg_lasd t left join source_crime_event e on e.source_id=3 and e.source_case_no=coalesce(t.incident_id,t.lurn_sak) where e.source_event_id is null;
