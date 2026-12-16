USE crime_management;
CREATE OR REPLACE SQL SECURITY DEFINER VIEW v_source_search AS
SELECT e.source_event_id,e.source_case_no,e.event_time AS case_time,e.reported_time,e.source_area,e.address,m.source_code,m.source_crime_desc AS case_type,m.source_crime_code,o.part_category,c.nature,c.category_code,c.category_name,sd.source_status_code,sd.source_status_desc,sd.source_status_cn
FROM (SELECT fn_has_permission('source.read') allowed LIMIT 1) a
STRAIGHT_JOIN source_crime_event e FORCE INDEX(ix_source_event_time) ON a.allowed=1
STRAIGHT_JOIN case_source_link l ON l.source_event_id=e.source_event_id AND l.link_type='primary'
STRAIGHT_JOIN source_crime_offense o ON o.source_event_id=e.source_event_id
STRAIGHT_JOIN crime_type_mapping m ON m.mapping_id=o.mapping_id
STRAIGHT_JOIN crime_category c ON c.category_id=m.category_id
LEFT JOIN source_event_status es ON es.source_event_id=o.source_event_id
LEFT JOIN source_status_dict sd ON sd.status_id=es.status_id;
GRANT SELECT ON crime_management.v_source_search TO 'crime_manager'@'%';
