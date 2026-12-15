source lapd_hours.sql
select count(*) from hours_la;
update stg_lapd s join hours_la h on h.n=s.dr_no set s.date_occ=date(s.date_occ)+interval h.t minute;
select 'stage times',row_count();
update source_crime_event e join hours_la h on h.n=e.source_case_no set e.event_time=date(e.event_time)+interval h.t minute where e.source_id=2;
select 'event times',row_count();
delete from stg_lasd where incident_date<'2020-01-01' or incident_date>='2025-01-01';
select count(*),count(distinct coalesce(incident_id,lurn_sak)) from stg_lasd;
