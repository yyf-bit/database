# 多源数据导入与权限实现说明

## 数据范围

导入 Chicago、LAPD 和 LASD 2020–2024 年记录。Chicago 的 `case_number`、LAPD 的 `DR_NO`、LASD 的 `Incident ID/LURN_SAK` 分别作为来源案件号；统一案件号格式为 `SOURCE:SOURCE_CASE_NO`。

LAPD 与 LASD 的区域编码分别保存为 `source_crime_event.source_area`，不把两套辖区编码直接互换。只有同一来源内来源案件号相同的记录才去重；跨来源记录默认保留为不同事件，`case_source_link` 可人工确认后追加 `related` 关联。

## 字段映射

| 统一字段 | Chicago | LAPD | LASD |
|---|---|---|---|
| source_case_no | case_number | dr_no | Incident ID 或 LURN_SAK |
| event_time | date | DATE OCC | Incident Date |
| reported_time | NULL，使用 event_time | Date Rptd | Incident Reported Date |
| crime_type | primary_type + description | Crm Cd Desc | Category + Stat Desc |
| source_area | district | AREA NAME / Rpt Dist No | Reporting District / Unit Name |
| address | block | LOCATION | Address |

原始 JSON 保存在 `raw_payload`，便于审计和重新映射。公开数据没有可靠的涉案人员姓名、办案人员和案件状态，统一案件层不虚构这些字段。

## 角色

- `public`：只读匿名统计。
- `officer`：只能查询和维护本人主办案件。
- `regional_manager`：查看所属区域全部案件，可分派本区域案件。
- `technician`：账号、角色、来源导入和审计管理。

普通警员和区域负责人不能通过网页隐藏按钮绕过数据库权限；最终权限应在视图、存储过程和触发器中再次校验。

## 网页接入

`crime_demo` 是本地 MySQL 网页应用。`crime_demo/web/multi-source.html` 是多源查询页面骨架；后端需要增加 `/api/source-cases`，调用 `v_source_case_search` 并按当前账号角色附加行级过滤。若暂不扩展 C++ 后端，可先通过现有案件工作台和 SQL 视图验证数据。
