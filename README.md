# 洛杉矶城市犯罪事件管理系统

基于 MySQL、C++17 和原生 JavaScript 的本地演示应用，使用 LAPD 与 LASD 2020–2024 年数据。公众可查看汇总统计、案件地图、犯罪分类和受害人分析。工作人员按账号权限进入案件工作台或系统维护区。

## 在已有数据库的 Windows 电脑上启动

在仓库根目录打开 PowerShell。已有本地运行文件时执行以下命令。

```powershell
.\crime_demo\start.bat
```

浏览器打开 [本地网站](http://127.0.0.1:8088)。从源码首次构建需要 Visual Studio C++ 工具链、MySQL 开发库和本机账号配置。构建入口为 [build.ps1](crime_demo/build.ps1)，默认 MySQL 安装目录为 `E:\MySQL\Server`。

## 目录导航

| 目录 | 内容 |
| --- | --- |
| [crime_demo](crime_demo/) | 服务端 src、网页 web、测试 tests、截图 screenshots 和启动工具 |
| [database/core](database/core/) | 基础结构、权限脚本与历史备份 |
| [database/import](database/import/) | 多源数据导入、修复和检查 SQL |
| [database/app](database/app/) | 工作台权限、案件状态、分类、统计视图与受害人表 |
| [database/reference](database/reference/) | 分类标签、来源状态计数 |
| [scripts](scripts/) | Python 数据处理、构建和验证工具 |
| [docs](docs/) | 数据库设计说明与历史导入方案 |
| [reports](reports/) | 历史数据库验证和性能结果 |

## 数据维护

从仓库根目录运行 Python 脚本。原始 CSV 放在本地 `data/`，数据库账号配置保存在根目录 `database_accounts.json`。这些文件及编译产物均未随仓库分发。历史备份不包含完整的现行数据和所有升级步骤，数据库目录中的脚本不能按文件名顺序批量执行。

- [地图汇总](scripts/build_heatmap.py) 读取两种来源的 CSV，更新网页中的网格快照。运行后将 `crime_demo/web/index.html` 同步到 `crime_demo/bin/web/`。
- [受害人导入](scripts/import_victims.py) 依赖已有案件和犯罪分类数据，使用 [victims.sql](database/app/victims.sql) 刷新 LAPD 匿名记录与汇总。LASD 未提供受害人特征。
- [项目进度](PROGRESS.md) 保留历史操作记录。旧记录中根目录的 Python 工具已迁至 scripts，应用 SQL 已迁至 database/app。
