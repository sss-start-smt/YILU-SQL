# 忆路同行｜Python × SQL 产品证据分析 V4：养老机构 + 社区 + To G

> **版本**：V4 社区 ToG 版｜2026-08-15  
> **分析目的**：验证「为什么做、在哪做、通过谁进入」，而不是证明产品已经有效。  
> **技术栈**：Python + SQLite + SQL + Markdown

---

## 项目概述

本项目是「忆路同行」的产品证据数据底座，围绕养老机构与社区两个线下服务入口，用 SQL 对公开数据进行系统性分析，回答三个核心问题：

1. **场景是否成立**：养老机构与社区是否是规模化、可组织的老年服务入口？
2. **需求与供给是否真实**：老人是否存在陪伴/表达/生命回顾的潜在需求？生命故事服务是否真实存在？
3. **渠道与支付机制是否存在**：机构 B2B 之外，社区 / 民政 / 街道是否存在 To G 或 B2B2G 的制度入口？

V4 在 V3 的「机构场景、心理需求、生命故事供给、流程摩擦、AI 机会、支付环境」基础上，新增 **社区服务网络 + 社区生命故事案例 + 政府购买服务 / To G 制度路径**。

---

## 快速开始

### 1. 打开数据库

下载仓库后，用 DBeaver、DB Browser for SQLite 或任何 SQLite 客户端打开：

```text
yilu_sql_product_evidence_v4_community_tog.db
```

### 2. 运行 SQL 分析

按顺序执行 `sql/` 目录下的脚本：

| 文件 | 内容 |
| --- | --- |
| `sql/00_schema.sql` | 表结构与核心视图 |
| `sql/01_data_quality.sql` | 数据质量检查 |
| `sql/02_analysis_queries.sql` | 核心场景分析 |
| `sql/03_product_evidence_queries.sql` | 产品证据链分析 |
| `sql/04_community_tog_queries.sql` | 社区 × To G 专项分析 |

### 3. 阅读完整报告

推荐从这里开始：

- **[YILU_SQL_ANALYSIS_REPORT.md](YILU_SQL_ANALYSIS_REPORT.md)** —— 完整的数据分析报告（项目概述 → 数据质量 → 场景分析 → 产品证据链 → 社区 ToG 机会 → 结论与下一步）
- **[ANALYSIS.md](ANALYSIS.md)** —— 核心结论与分析边界
- **[docs/DATA_DICTIONARY.md](docs/DATA_DICTIONARY.md)** —— 数据字典与口径说明
- **[docs/V4_VALIDATION.md](docs/V4_VALIDATION.md)** —— V4 验证报告

---

## 仓库结构

```text
.
├── README.md                              # 本文件
├── YILU_SQL_ANALYSIS_REPORT.md            # 完整数据分析报告（推荐入口）
├── ANALYSIS.md                            # 核心分析结论
├── MANIFEST_SHA256_V4.txt                 # 文件完整性校验
├── yilu_sql_product_evidence_v4_community_tog.db   # SQLite 数据库
├── 忆路同行_SQL产品证据数据底座_V4_社区ToG_2026-08-15.xlsx
├── 忆路同行_SQL产品证据数据底座_V4_社区ToG_2026-08-15.csv
│
├── assets/                                # 可视化图表
│   ├── 01_aging_population_trend.png
│   ├── 02_psychological_need_background.png
│   ├── 03_provider_landscape.png
│   ├── 04_disclosed_duration_cases.png
│   ├── 05_policy_funding_trend.png
│   └── 06_community_facilities_trend.png
│
├── data/                                  # 源数据 CSV（14 张表）
├── docs/                                  # 数据字典、分析计划、验证报告
├── sample_outputs/                        # 样本输出 CSV
└── sql/                                   # SQL 分析脚本
```

---

## 核心数据表

| 表名 | 说明 |
| --- | --- |
| `national_aging_population` | 全国 60+/65+ 人口与占比（2019—2025） |
| `national_eldercare_supply` | 全国养老机构、床位与结构 |
| `zhejiang_eldercare_2024` | 浙江省 2024 年养老核心指标 |
| `zhejiang_city_resources_2025_to_verify` | 浙江 11 市养老资源（待核验） |
| `memory_projects` | 生命故事 / 记忆项目案例 |
| `memory_project_people` | 项目服务人数（按业务阶段分层） |
| `memory_project_outputs` | 项目产出（按产出类型分组） |
| `psychological_need_evidence` | 机构老人心理 / 情绪需求背景 |
| `policy_funding_evidence` | 养老服务财政资金 |
| `community_service_network` | 社区养老设施与服务网络 |
| `tog_policy_procurement_evidence` | To G 政策与采购机制 |
| `community_life_story_cases` | 社区生命故事项目案例 |
| `sources` | 数据来源登记与证据等级 |

---

## V4 回答的核心问题

1. 社区是否是一个足够规模化的第二服务入口？
2. 生命故事是否真的在社区场景发生？
3. 民政 / 街道 / 社区是否存在通过政府购买、公益创投、委托运营等方式引入社会力量的制度路径？
4. 忆路同行如果未来 To G，应该直接卖政府，还是先走 B2B2G？
5. To G 产品需要补哪些项目管理、绩效、审计和合规能力？

---

## 关键发现

### 可以说

- 全国 60 岁以上人口 2019—2025 年从 2.54 亿增至 3.23 亿，CAGR 4.12%，服务对象规模持续扩大；
- 养老供给结构转型：总床位回落，护理型床位占比从 58.9% 提升至 65.7%；
- 社区养老服务机构和设施 2021—2024 年从 31.8 万个增至 36.6 万个，社区成为机构之外的第二入口；
- 生命故事服务已真实存在，供给者包括养老机构、高校团队、社区社工 / 公益组织、商业 AI 团队；
- 社区生命故事项目（如广州番禺东丽社区「岁月光辉」）显示显著的组织协同成本，是 AI + 工作流可优化空间；
- 政府购买服务、社区嵌入式服务设施、城乡三级养老服务网络构成 To G / B2G 的制度基础；
- B2B2G（通过已承接政府项目的社工机构 / 养老运营商进入）是早期最现实的 To G 过渡路线。

### 不能说

- 社区设施数量 = 潜在客户数量 / 采购单位数量；
- 政府一定愿意采购忆路同行；
- 生命故事已经是浙江 2026 政府购买服务目录的独立条目；
- 养老财政资金可直接计入忆路同行市场规模；
- AI 一定比非 AI 更快更好（公开材料中仅 1 个项目明确使用 AI）。

---

## 推荐商业验证顺序

```text
养老机构 B2B → 社工/养老运营商 B2B2G → 社区小项目 To G → 直接政府采购验证
```

这是策略假设，需要通过真实采购人访谈与项目验证继续证伪 / 证实。

---

## 验证状态

- **SQL 验证**：`01_data_quality.sql`、`02_analysis_queries.sql`、`03_product_evidence_queries.sql`、`04_community_tog_queries.sql` 均已在 SQLite 数据库完整执行，无异常；
- **Excel 验证**：关键范围无公式错误；
- **数据校验**：`MANIFEST_SHA256_V4.txt` 提供文件完整性校验。

---

## 技术栈

- **数据库**：SQLite3
- **查询语言**：SQL（窗口函数、CASE 分层、聚合分组）
- **数据处理**：Python + Pandas
- **可视化**：Matplotlib / Seaborn
- **文档**：Markdown

---

## 下一步验证

要把「有政策入口」升级成「知道怎么卖、卖给谁、按什么验收」，建议：

1. 访谈 2–3 位街道 / 社区养老负责人；
2. 访谈 1–2 家承接政府项目的社工 / 养老运营商；
3. 收集 3–5 份养老 / 老年文化 / 社会工作类真实采购文件；
4. 拆解采购主体、预算、评分标准、服务指标、验收方式；
5. 据此反推忆路同行 To G 版最小产品、绩效报表与项目报价。

---

## 相关文档

- [YILU_SQL_ANALYSIS_REPORT.md](YILU_SQL_ANALYSIS_REPORT.md) —— 完整数据分析报告
- [ANALYSIS.md](ANALYSIS.md) —— 核心分析结论
- [docs/DATA_DICTIONARY.md](docs/DATA_DICTIONARY.md) —— 数据字典
- [docs/SQL_ANALYSIS_PLAN.md](docs/SQL_ANALYSIS_PLAN.md) —— SQL 分析计划
- [docs/V4_VALIDATION.md](docs/V4_VALIDATION.md) —— V4 验证报告
- [docs/V4_COMMUNITY_TOG_POSITIONING.md](docs/V4_COMMUNITY_TOG_POSITIONING.md) —— 社区 ToG 定位

---

*最后更新：2026-08-25*
