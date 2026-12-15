USE crime_management;
CREATE OR REPLACE SQL SECURITY DEFINER VIEW v_workbench_classified AS
SELECT d.*,e.source_case_no,e.source_area,e.reported_time,e.event_time,e.address AS source_address,m.source_code,m.source_category,o.part_category,m.source_crime_desc,m.source_crime_code,c.nature,c.category_code,c.category_name,sd.source_status_code,sd.source_status_desc,sd.source_status_cn
FROM v_case_details d LEFT JOIN case_source_link l ON l.case_id=d.case_id AND l.link_type='primary'
LEFT JOIN source_crime_event e ON e.source_event_id=l.source_event_id
LEFT JOIN source_crime_offense o ON o.source_event_id=l.source_event_id
LEFT JOIN crime_type_mapping m ON m.mapping_id=o.mapping_id
LEFT JOIN crime_category c ON c.category_id=m.category_id
LEFT JOIN source_event_status es ON es.source_event_id=o.source_event_id
LEFT JOIN source_status_dict sd ON sd.status_id=es.status_id;
