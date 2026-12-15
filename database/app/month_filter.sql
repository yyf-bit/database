USE crime_management;
CREATE TABLE stat_month_area_type(
 case_month CHAR(7) NOT NULL, mapping_id SMALLINT UNSIGNED NOT NULL,
 area_name VARCHAR(120) NOT NULL,total_cases BIGINT NOT NULL,
 PRIMARY KEY(case_month,mapping_id,area_name),
 FOREIGN KEY(mapping_id) REFERENCES crime_type_mapping(mapping_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
INSERT INTO stat_month_area_type
SELECT DATE_FORMAT(o.event_at,'%Y-%m'),o.mapping_id,
COALESCE(NULLIF(TRIM(IF(s.source_code='LAPD',SUBSTRING_INDEX(e.source_area,' / ',1),SUBSTRING_INDEX(e.source_area,' / ',-1))),''),'UNKNOWN'),COUNT(*)
FROM source_crime_event e FORCE INDEX(PRIMARY) STRAIGHT_JOIN source_crime_offense o ON o.source_event_id=e.source_event_id
STRAIGHT_JOIN crime_source s ON s.source_id=e.source_id
WHERE o.mapping_id IS NOT NULL
GROUP BY 1,2,3;
SELECT count(*),sum(total_cases) FROM stat_month_area_type;
