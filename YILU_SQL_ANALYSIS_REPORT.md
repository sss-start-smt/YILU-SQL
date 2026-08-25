# Python × SQL｜忆路同行养老与社区 ToG 机会分析

> **项目**：忆路同行  
> **分析目的**：验证「为什么做、在哪做、通过谁进入」，而不是证明产品已经有效。  
> **数据周期**：全国 2019—2025；浙江/杭州 2022—2024  
> **报告版本**：V4 社区 ToG 版｜2026-08-15

---

## 项目概述

本报告运用 **Python + SQL** 对养老行业公开数据、生命故事服务案例、社区养老网络及政府购买服务政策进行系统性分析，围绕三个核心问题展开：

1. **场景是否成立**：养老机构与社区是否是规模化、可组织的老年服务入口？
2. **需求与供给是否真实**：老人是否存在陪伴/表达/生命回顾的潜在需求？生命故事服务是否真实存在？
3. **渠道与支付机制是否存在**：机构 B2B 之外，社区 / 民政 / 街道是否存在 To G 或 B2B2G 的制度入口？

**明确不能证明的结论**：

- 忆路同行已经提升效率 X%；
- 老人一定愿意持续使用；
- 养老机构或政府一定愿意付费；
- 某笔养老财政资金可以直接采购忆路同行；
- 生命故事已经是政府采购目录里的独立服务条目。

![全国老龄化趋势](assets/01_aging_population_trend.png)

---

## 数据集概览

本分析基于 SQLite 数据库 `yilu_sql_product_evidence_v4_community_tog.db`，共 15 张核心表，覆盖人口、供给、项目、政策、社区网络五大主题。

| 表名 | 记录数 | 说明 |
| --- | --- | --- |
| sources | 50 | 数据来源登记与证据等级 |
| national_aging_population | 7 | 全国 60+/65+ 人口与占比 |
| national_eldercare_supply | 6 | 全国养老机构、床位与结构 |
| zhejiang_eldercare_2024 | 1 | 浙江省 2024 年养老核心指标 |
| zhejiang_city_resources_2025_to_verify | 11 | 浙江 11 市养老资源（待核验） |
| zhejiang_city_population_2024 | 11 | 浙江 11 市常住人口（分母） |
| memory_projects | 14 | 生命故事/记忆项目案例 |
| memory_project_people | 10 | 项目服务人数（按业务阶段） |
| memory_project_outputs | 8 | 项目产出（按产出类型） |
| market_evidence | 7 | 市场规模与支付环境证据 |
| psychological_need_evidence | 6 | 机构老人心理/情绪需求背景 |
| policy_funding_evidence | 4 | 养老服务财政资金 |
| community_service_network | 22 | 社区养老设施与服务网络 |
| tog_policy_procurement_evidence | 9 | To G 政策与采购机制 |
| community_life_story_cases | 4 | 社区生命故事项目案例 |

---

## 技术栈

- **数据模型**：星型/雪花型混合（项目事实表 + 来源/人口/供给维度表）
- **数据库**：SQLite3
- **查询语言**：SQL（窗口函数 `LAG()`、`CASE` 分层、聚合分组）
- **可视化**：Python Matplotlib / Seaborn（输出 PNG 图表置于 `assets/`）
- **分析方法**：时间序列分析、同比/CAGR、供给结构分解、案例分层统计、证据等级矩阵

---

## 一、数据探索与质量检查

> 数据分析的第一步不是直接做复杂计算，而是看清原始数据的样子——数据量多大？有没有缺失？有没有异常值？表之间的关联关系是否一致？

本章对所有核心表进行：数据总览 → 来源核验 → 口径一致性 → 异常值/重复值检查，确保后续结论建立在可信底座上。

### 1.1 数据总览

```sql
SELECT 'sources' AS 表名, COUNT(*) AS 记录数 FROM sources
UNION ALL SELECT 'national_aging_population', COUNT(*) FROM national_aging_population
UNION ALL SELECT 'national_eldercare_supply', COUNT(*) FROM national_eldercare_supply
UNION ALL SELECT 'zhejiang_eldercare_2024', COUNT(*) FROM zhejiang_eldercare_2024
UNION ALL SELECT 'zhejiang_city_resources_2025_to_verify', COUNT(*) FROM zhejiang_city_resources_2025_to_verify
UNION ALL SELECT 'zhejiang_city_population_2024', COUNT(*) FROM zhejiang_city_population_2024
UNION ALL SELECT 'memory_projects', COUNT(*) FROM memory_projects
UNION ALL SELECT 'memory_project_people', COUNT(*) FROM memory_project_people
UNION ALL SELECT 'memory_project_outputs', COUNT(*) FROM memory_project_outputs
UNION ALL SELECT 'market_evidence', COUNT(*) FROM market_evidence
UNION ALL SELECT 'psychological_need_evidence', COUNT(*) FROM psychological_need_evidence
UNION ALL SELECT 'policy_funding_evidence', COUNT(*) FROM policy_funding_evidence
UNION ALL SELECT 'community_service_network', COUNT(*) FROM community_service_network
UNION ALL SELECT 'tog_policy_procurement_evidence', COUNT(*) FROM tog_policy_procurement_evidence
UNION ALL SELECT 'community_life_story_cases', COUNT(*) FROM community_life_story_cases;
```

**查询结果**

| 表名 | 记录数 |
| --- | --- |
| sources | 50 |
| national_aging_population | 7 |
| national_eldercare_supply | 6 |
| zhejiang_eldercare_2024 | 1 |
| zhejiang_city_resources_2025_to_verify | 11 |
| zhejiang_city_population_2024 | 11 |
| memory_projects | 14 |
| memory_project_people | 10 |
| memory_project_outputs | 8 |
| market_evidence | 7 |
| psychological_need_evidence | 6 |
| policy_funding_evidence | 4 |
| community_service_network | 22 |
| tog_policy_procurement_evidence | 9 |
| community_life_story_cases | 4 |

**分析结论**

- 数据来源 50 条，核心事实表规模适中，适合案例驱动型分析；
- 全国时间序列 7 年、6 年，足以观察老龄化与供给的长期趋势；
- 生命故事项目 14 条、社区案例 4 条，属于「真实存在」的定性证据，不足以支撑市场规模测算。

### 1.2 来源证据等级与核验状态

```sql
SELECT evidence_level AS 证据等级, verification_status AS 核验状态, COUNT(*) AS 来源数
FROM sources
GROUP BY evidence_level, verification_status
ORDER BY evidence_level, verification_status;
```

**查询结果**

| 证据等级 | 核验状态 | 来源数 |
| --- | --- | --- |
| A | VERIFIED_OFFICIAL_REPRINT | 5 |
| A | VERIFIED_PRIMARY | 23 |
| B | TO_VERIFY_EXACT_PAGE | 4 |
| B | USER_PROVIDED_EXACT_URL | 1 |
| B | VERIFIED_MIRROR | 2 |
| B | VERIFIED_SECONDARY | 7 |
| C | TO_VERIFY_EXACT_PAGE | 1 |
| C | VERIFIED_SECONDARY | 1 |
| D | TO_VERIFY | 6 |

**分析结论**

- A/B 级已核验来源共 37 条，是核心结论的主要依据；
- `USER_PROVIDED_EXACT_URL` 与 `TO_VERIFY_*` 状态不进入核心结论；
- D 级 6 条仅作背景参考，不用于支撑商业判断。

### 1.3 口径一致性检查

本数据集对关键口径做了显式标记：

- **全国老龄化时间序列**：2020 为普查时点，2021 与 2020 不做严格同比；2022 起相邻年份可同比。
- **养老床位 vs 老年人口**：2020 人口为普查时点、供给为年末口径，两者存在时点差异。
- **AI 使用状态**：仅「憶镜 AI 回忆录」明确记为 `YES`，其余项目为 `UNKNOWN`（不能当作 `NO`）。
- **服务人数**：按 `service_stage` 分层，禁止跨阶段直接相加。
- **产出**：按 `output_type` 分组，回忆录/合集/纪录片/电子档案不做混加。
- **浙江城市表**：只能计算「每万常住人口床位」，不能叫「每万老人床位」。

**整体评估**：✅ 数据质量良好，口径边界清晰，核心结论只使用 `v_core_sources` 视图过滤后的 A/B 已核验数据。

---

## 二、核心场景分析

### 2.1 全国老龄人口趋势

```sql
SELECT
  year AS "年份",
  population_60_plus_10k AS "60岁以上人口_万",
  share_60_plus_pct AS "占比_60plus_pct",
  statistical_time_basis AS "统计时点",
  comparable_with_previous_year AS "可同比"
FROM national_aging_population
ORDER BY year;
```

**查询结果**

| 年份 | 60岁以上人口_万 | 占比_60plus_pct | 统计时点 | 可同比 |
| --- | --- | --- | --- | --- |
| 2019 | 25388.0 | 18.1 | year_end |  |
| 2020 | 26402.0 | 18.7 | census_2020_11_01 | 0 |
| 2021 | 26736.0 | 18.9 | year_end | 0 |
| 2022 | 28004.0 | 19.8 | year_end | 1 |
| 2023 | 29697.0 | 21.1 | year_end | 1 |
| 2024 | 31031.0 | 22.0 | year_end | 1 |
| 2025 | 32338.0 | 23.0 | year_end | 1 |

**分析结论**

- 2019—2025 年，全国 60 岁以上人口从 2.54 亿增至 3.23 亿，占比从 18.1% 升至 23.0%；
- 2019—2025 CAGR 为 **4.12%**，服务对象规模长期存在且持续扩大；
- 2020/2021 因普查时点差异，不输出严格同比，2022 起进入年末统计可比区间。

### 2.2 养老供给结构变化

```sql
SELECT
  year AS 年份,
  total_beds_10k AS 总床位_万,
  institution_beds_10k AS 机构床位_万,
  community_beds_10k AS 社区床位_万,
  ROUND(community_beds_10k / total_beds_10k * 100, 2) AS 社区床位占比_pct,
  nursing_bed_share_pct AS 护理型床位占比_pct
FROM national_eldercare_supply
ORDER BY year;
```

**查询结果**

| 年份 | 总床位_万 | 机构床位_万 | 社区床位_万 | 社区床位占比_pct | 护理型床位占比_pct |
| --- | --- | --- | --- | --- | --- |
| 2019 | 775.0 | 438.8 | 336.2 | 43.38 |  |
| 2020 | 821.0 | 488.2 | 332.8 | 40.54 |  |
| 2021 | 815.9 | 503.6 | 312.3 | 38.28 |  |
| 2022 | 829.4 | 518.3 | 311.1 | 37.51 |  |
| 2023 | 823.0 | 517.2 | 305.8 | 37.16 | 58.9 |
| 2024 | 799.3 | 507.7 | 291.5 | 36.47 | 65.7 |

**分析结论**

- 总床位 2024 年回落至 799.3 万张，说明养老供给正在从「铺床位」转向「调结构」；
- 护理型床位占比从 2023 年 58.9% 提升至 2024 年 65.7%，机构侧对专业照护能力要求提高；
- 社区床位占比下降，不等于社区网络萎缩，而可能与统计口径调整、机构床位集中有关。

### 2.3 浙江 11 市民办参与度排名

```sql
SELECT
  city AS 城市,
  institutions AS 机构数,
  private_institutions AS 民办机构数,
  private_institution_share_pct AS 民办机构占比_pct,
  beds_10k AS 床位_万,
  private_bed_share_pct AS 民办床位占比_pct,
  beds_per_institution AS 单机构平均床位,
  verification_status AS 核验状态
FROM zhejiang_city_resources_2025_to_verify
ORDER BY private_institution_share_pct DESC;
```

**查询结果**

| 城市 | 机构数 | 民办机构数 | 民办机构占比_pct | 床位_万 | 民办床位占比_pct | 单机构平均床位 | 核验状态 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 台州 | 260 | 191 | 73.46 | 3.11 | 69.13 | 119.6 | TO_VERIFY |
| 绍兴 | 124 | 68 | 54.84 | 1.93 | 64.25 | 155.6 | TO_VERIFY |
| 温州 | 231 | 125 | 54.11 | 2.45 | 54.29 | 106.1 | TO_VERIFY |
| 湖州 | 76 | 39 | 51.32 | 1.2 | 47.5 | 157.9 | TO_VERIFY |
| 杭州 | 228 | 106 | 46.49 | 3.32 | 42.47 | 145.6 | TO_VERIFY |
| 宁波 | 235 | 109 | 46.38 | 4.47 | 41.83 | 190.2 | TO_VERIFY |
| 金华 | 138 | 63 | 45.65 | 2.23 | 35.87 | 161.6 | TO_VERIFY |
| 衢州 | 89 | 40 | 44.94 | 1.05 | 35.24 | 118.0 | TO_VERIFY |
| 丽水 | 67 | 25 | 37.31 | 1.0 | 30.0 | 149.3 | TO_VERIFY |
| 嘉兴 | 84 | 20 | 23.81 | 1.74 | 28.16 | 207.1 | TO_VERIFY |
| 舟山 | 47 | 10 | 21.28 | 0.62 | 24.19 | 131.9 | TO_VERIFY |

**分析结论**

- 台州、绍兴、温州民办机构占比超过 50%，市场化程度较高；
- 杭州机构数 228 家、床位 3.32 万，单机构平均床位 145.6 张，规模与密度均处前列；
- 本表 `verification_status` 均为 `TO_VERIFY`，仅作探索性参考，不进入核心结论。

---

## 三、产品证据链分析

### 3.1 生命故事服务供给者类型

```sql
SELECT organization_type AS 供给者类型, COUNT(*) AS 项目数
FROM memory_projects
GROUP BY organization_type
ORDER BY 项目数 DESC, 供给者类型;
```

**查询结果**

| 供给者类型 | 项目数 |
| --- | --- |
| 养老机构内部项目 | 2 |
| 高校团队 | 2 |
| 高校志愿服务 | 2 |
| 养老机构/媒体项目 | 1 |
| 养老机构公益项目 | 1 |
| 商业AI团队 | 1 |
| 深度观察/写作项目 | 1 |
| 社区公益 | 1 |
| 社区社会工作 | 1 |
| 街道/代际公益 | 1 |
| 街道/社区项目 | 1 |

![服务供给者格局](assets/03_provider_landscape.png)

**分析结论**

- 供给者高度分散：养老机构、高校团队、社区社工/公益组织、商业 AI 团队均有参与；
- 尚无头部规模化服务商，说明市场处于早期、工具化机会存在；
- 机构侧与社区侧各占一定比例，支持「双渠道进入」假设。

### 3.2 AI 使用状态与效率线索

```sql
SELECT ai_usage_status AS AI使用状态, COUNT(*) AS 项目数
FROM memory_projects
GROUP BY ai_usage_status;
```

**查询结果**

| AI使用状态 | 项目数 |
| --- | --- |
| UNKNOWN | 13 |
| YES | 1 |

```sql
SELECT project_name AS 项目名称,
       duration_min_days AS 最小周期_天,
       duration_max_days AS 最大周期_天,
       ai_usage_status AS AI使用状态,
       notes AS 备注
FROM memory_projects
WHERE ai_usage_status='YES';
```

**查询结果**

| 项目名称 | 最小周期_天 | 最大周期_天 | AI使用状态 | 备注 |
| --- | --- | --- | --- | --- |
| 憶镜AI回忆录 | 3.0 | 4.0 | YES | AI约60%基础整理、人工40%创作；700+按公开报道保守记700 |

**分析结论**

- 公开材料中仅 1 个项目明确使用 AI，其余 13 个为 `UNKNOWN`；
- `UNKNOWN` 不等于 `NO`，只能说明公开披露不足；
- 憶镜 AI 回忆录披露 3—4 天周期、AI 承担约 60% 基础整理，是 AI 效率潜力的个案线索，但不能直接推广为「AI 一定更快」。

### 3.3 已披露服务人数（按业务阶段分层）

```sql
SELECT
  p.project_name AS 项目名称,
  pp.service_stage AS 业务阶段,
  pp.people_count AS 人数,
  p.organization_type AS 供给者类型,
  p.evidence_level AS 证据等级
FROM memory_project_people pp
JOIN memory_projects p USING(project_id)
ORDER BY pp.service_stage, pp.people_count DESC;
```

**查询结果**

| 项目名称 | 业务阶段 | 人数 | 供给者类型 | 证据等级 |
| --- | --- | --- | --- | --- |
| 声音博物馆 | AUDIO_ARCHIVE_CREATED | 300.0 | 社区社会工作 | B |
| 银龄灯塔 | CONTACTED | 50.0 | 养老机构/媒体项目 | B |
| 何以安宁 | INTERVIEWED | 20.0 | 高校志愿服务 | B |
| 生如夏花 | INTERVIEWED | 16.0 | 街道/社区项目 | D |
| 憶镜AI回忆录 | MEMOIR_COMPLETED | 700.0 | 商业AI团队 | B |
| 忆述光华 | MEMOIR_COMPLETED | 8.0 | 高校团队 | A |
| 金生怡养院生命故事书 | MEMOIR_COMPLETED | 6.0 | 养老机构内部项目 | B |
| 恒星传家宝 | MEMOIR_COMPLETED | 5.0 | 养老机构公益项目 | B |
| 忆述光华 | SERVICE_AGREEMENT | 30.0 | 高校团队 | A |
| 东丽社区长者生命故事 | STORY_COLLECTION_PARTICIPANT | 20.0 | 社区公益 | B |

**分析结论**

- 不同 `service_stage` 代表不同业务口径，禁止直接相加；
- `MEMOIR_COMPLETED` 阶段披露人数 719 人（跨 4 个项目），是「已交付」的核心观察；
- 社区社会工作项目（声音博物馆）在音频档案阶段覆盖 300 人，显示社区触点可规模化。

### 3.4 产出类型分组

```sql
SELECT
  output_type AS 产出类型,
  unit AS 单位,
  SUM(output_count) AS 披露数量,
  COUNT(DISTINCT project_id) AS 项目数
FROM memory_project_outputs
GROUP BY output_type, unit
ORDER BY 披露数量 DESC;
```

**查询结果**

| 产出类型 | 单位 | 披露数量 | 项目数 |
| --- | --- | --- | --- |
| INDIVIDUAL_ELECTRONIC_MEMOIR | 份 | 700.0 | 1 |
| THEME_DOCUMENTARY | 部 | 30.0 | 1 |
| INDIVIDUAL_MEMOIR | 本 | 11.0 | 2 |
| INDIVIDUAL_PRINT_MEMOIR | 本 | 8.0 | 1 |
| COLLECTION_BOOK | 本 | 6.0 | 2 |
| OBSERVATION_BOOK | 本 | 1.0 | 1 |

**分析结论**

- 产出形态多元：个人电子回忆录、印刷回忆录、合集、纪录片、观察书、声音档案；
- 电子回忆录 700 份来自憶镜 AI 项目，显著高于其他形态，反映 AI 在规模化生产上的可能性；
- 不同产出类型服务成本与定价差异大，不做混加。

### 3.5 心理/情绪需求背景

![心理需求背景](assets/02_psychological_need_background.png)

**分析结论**

- 公开调研显示，养老机构老人存在抑郁、焦虑、认知下降及社会参与不足等心理/情绪背景；
- 这些证据只能支持「存在潜在需求背景」，不能证明生命故事服务具有治疗疗效；
- 产品定位应围绕「陪伴、表达、价值感、代际连接」展开，而非医疗/心理干预。

### 3.6 政策与支付环境

![政策资金趋势](assets/05_policy_funding_trend.png)

**分析结论**

- 养老服务财政补贴资金持续增长，说明行业存在公共支付环境；
- 但「养老财政资金存在」不等于「忆路同行可直接获得预算」；
- 需进一步定位具体采购门类、预算科目与验收方式。

---

## 四、社区 × ToG 机会分析

### 4.1 全国社区养老设施网络 2021—2024

```sql
WITH t AS (
  SELECT
    year,
    value_numeric AS community_facilities_10k,
    LAG(value_numeric) OVER (ORDER BY year) AS prev_value
  FROM v_community_network_core
  WHERE geography='全国' AND metric='社区养老服务机构和设施'
)
SELECT
  year AS 年份,
  community_facilities_10k AS 社区设施_万个,
  ROUND(
    CASE WHEN prev_value IS NOT NULL
      THEN (community_facilities_10k / prev_value - 1) * 100
    END, 2
  ) AS 同比增速_pct
FROM t
ORDER BY year;
```

**查询结果**

| 年份 | 社区设施_万个 | 同比增速_pct |
| --- | --- | --- |
| 2021 | 31.8 |  |
| 2022 | 34.7 | 9.12 |
| 2023 | 36.3 | 4.61 |
| 2024 | 36.6 | 0.83 |

![社区设施趋势](assets/06_community_facilities_trend.png)

**分析结论**

- 2021—2024 年，全国社区养老服务机构和设施从 31.8 万个增至 36.6 万个；
- 社区已经形成大规模老年服务网络，是机构之外的第二类线下组织节点；
- **但**不能把「36.6 万个设施」直接写成「36.6 万个客户」——很多设施没有独立采购权，也不一定需要生命故事服务。

### 4.2 2024 全国/浙江社区服务触点

```sql
SELECT
  geography AS 地区,
  metric AS 指标,
  value_numeric AS 数值,
  unit AS 单位,
  service_layer AS 服务层级,
  evidence_role AS 证据角色
FROM v_community_network_core
WHERE year=2024 AND geography IN ('全国','浙江')
ORDER BY geography, service_layer, metric;
```

**查询结果**

| 地区 | 指标 | 数值 | 单位 | 服务层级 | 证据角色 |
| --- | --- | --- | --- | --- | --- |
| 全国 | 社区养老床位 | 291.5 | 万张 | 社区养老设施 | 容量证据 |
| 全国 | 社区养老服务机构和设施 | 36.6 | 万个 | 社区养老设施 | 规模/渠道证据 |
| 全国 | 老年助餐点 | 7.5 | 万个 | 社区高频服务触点 | 渠道触点证据 |
| 浙江 | 乡镇（街道）康养联合体 | 1235.0 | 个 | 乡镇/街道区域网络 | 渠道/组织证据 |
| 浙江 | 康养联合体覆盖率 | 85.78 | % | 乡镇/街道区域网络 | 覆盖证据 |
| 浙江 | 医疗卫生机构与社区居家养老服务照料机构签约合作 | 1.4 | 万对 | 社区协同网络 | 跨机构协同证据 |
| 浙江 | 老年助餐配送餐站点 | 1.28 | 万个 | 社区高频服务触点 | 渠道触点证据 |

**分析结论**

- 浙江已建立「街道/乡镇—社区—多主体协同」的养老网络：
  - 乡镇（街道）康养联合体 1235 个，覆盖率 85.78%；
  - 助餐配送餐站点 1.28 万个；
  - 医养签约合作 1.4 万对。
- 这组数据的价值不是证明生命故事需求，而是证明社区养老本身已经是多角色、多机构协同的服务网络，与忆路同行未来可能需要的「社区负责人 + 社工 + 志愿者 + 老人/家属 + 审核人」多角色协作形态相容。

### 4.3 杭州社区/数字养老网络

```sql
SELECT
  year AS 年份,
  metric AS 指标,
  value_numeric AS 数值,
  unit AS 单位,
  service_layer AS 服务层级
FROM v_community_network_core
WHERE geography='杭州'
ORDER BY year, community_metric_id;
```

**查询结果**

| 年份 | 指标 | 数值 | 单位 | 服务层级 |
| --- | --- | --- | --- | --- |
| 2022 | 镇街级居家养老服务中心 | 227.0 | 家 | 街道/乡镇 |
| 2022 | 村社级居家养老服务中心 | 2688.0 | 家 | 村/社区 |
| 2023 | 康养联合体 | 118.0 | 家 | 街道/乡镇 |
| 2024 | 养老服务商城服务商 | 400.0 | 家 | 数字养老平台 |
| 2024 | 互联网养老护理员 | 10000.0 | 人 | 数字养老平台 |
| 2024 | 养老服务项目类别 | 53.0 | 项 | 数字养老平台 |
| 2024 | 累计上门服务工单 | 1415.0 | 万单 | 数字养老平台 |
| 2024 | 保障老年人 | 40.0 | 万人 | 数字养老平台 |
| 2024 | 服务预警 | 13.5 | 万次 | 数字养老平台 |

**分析结论**

- 杭州已有比较成熟的社区与数字养老基础：
  - 镇街级服务中心 227 家、村社级 2688 家；
  - 养老服务商城 400+ 服务商、53 项服务类别；
  - 累计上门服务工单 1415 万+、保障老人 40 万+。
- 杭州的价值不是「市场一定最好」，而是已有社区养老、服务商平台、数字监管和村社试点基础，适合验证忆路同行是否能作为一个新的服务模块被机构/社会组织/政府项目接受。

### 4.4 已核验社区生命故事案例

```sql
SELECT
  project_name AS 项目名称,
  location AS 地点,
  delivery_model AS 交付模式,
  elderly_participants AS 参与老人数,
  activity_count AS 活动场次,
  volunteer_person_times AS 志愿者人次,
  volunteer_hours AS 志愿工时,
  output_type AS 产出类型,
  funding_model AS 资金来源,
  community_value AS 社区价值
FROM v_community_life_story_core
ORDER BY year, project_name;
```

**查询结果**

| 项目名称 | 地点 | 交付模式 | 参与老人数 | 活动场次 | 志愿者人次 | 志愿工时 | 产出类型 | 资金来源 | 社区价值 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 声音博物馆 | 成都 | 社区社会工作 | 300.0 |  |  |  | 声音档案/5本成果集/30+纪录片 | 未披露 | 空巢老人服务、社区陪伴与记忆记录 |
| 东丽社区长者生命故事·岁月光辉 | 广州番禺 | 社区慈善基金+社工站+青少年志愿者 | 20.0 | 5.0 | 300.0 | 800.0 | 长者生命故事集 | 社区慈善基金 | 代际交流、老人价值感、需求探访、社区治理 |

**分析结论**

- 社区生命故事不是假设，已有真实项目发生；
- 东丽社区案例：20 位长者、5 场活动、300+ 志愿者人次、约 800 小时志愿服务、社区慈善基金支持；
- 观察性比值约 **40 小时/位长者**，但这个数字包含招募、活动、采访、培训、组织、编辑等全部志愿工时，不能解释为「做一本回忆录需要 40 小时」；
- 真正说明：**社区生命故事项目不仅有内容生产成本，还有显著的组织协同成本**——这正是未来 AI + 工作流产品可能优化的部分。

### 4.5 ToG 制度与采购证据

```sql
SELECT
  geography AS "地区",
  year AS "年份",
  policy_or_mechanism AS "政策或机制",
  evidence_category AS "证据类别",
  likely_public_actor AS "可能公共主体",
  funding_or_procurement_mode AS "资金_采购方式",
  relevance_level AS "相关度"
FROM v_tog_policy_core
ORDER BY
  CASE relevance_level WHEN 'HIGH' THEN 1 WHEN 'MEDIUM_HIGH' THEN 2 ELSE 3 END,
  year DESC;
```

**查询结果**

| 地区 | 年份 | 政策或机制 | 证据类别 | 可能公共主体 | 资金_采购方式 | 相关度 |
| --- | --- | --- | --- | --- | --- | --- |
| 全国 | 2026 | 城乡三级养老服务网络建设管理指引 | 服务网络 | 县级民政/乡镇街道/村社区 | 政府统筹+社会力量运维 | HIGH |
| 浙江 | 2026 | 政府向社会力量购买服务指导性目录 | 采购目录 | 省/市/县财政及各部门 | 政府购买服务 | HIGH |
| 全国 | 2024 | 56个城市纳入社区嵌入式服务设施建设范围 | 试点扩围 | 试点城市政府 | 多渠道资金+后续运营主体 | HIGH |
| 杭州 | 2024 | 数字养老服务平台与村社试点 | 数字治理/运营 | 市/区民政及服务商 | 平台接入、工单、监管 | HIGH |
| 全国 | 2023 | 城市社区嵌入式服务设施建设工程 | 建设+运营机制 | 地方政府/发改/住建/民政 | 中央预算内投资、地方财政、专项债；市场化择优/委托经营 | HIGH |
| 全国 | 2022 | 政府购买城乡社区公共服务 | 购买机制 | 各级政府/财政/民政 | 政府购买服务 | HIGH |
| 浙江 | 2021 | 政府购买服务采购管理 | 采购与绩效 | 购买主体/财政部门 | 依法采购+全过程绩效管理 | HIGH |
| 浙江 | 2025 | 目录明细中的养老/文体/社工条目 | 采购目录明细 | 民政/社区治理等部门 | A0406/A0407/A1001等 | MEDIUM |
| 杭州/富阳 | 2024 | 公益创投引入社会组织参与社区养老 | 项目制/公益创投 | 区县/街道/社区/社会组织 | 公益创投+社区运营 | MEDIUM |

**分析结论**

- **To G / B2G 不是商业模式凭空想象**：养老与社区公共服务确实存在「政府组织 + 社会力量承接」的制度机制；
- 关键机制包括：政府购买服务、城市社区嵌入式服务设施建设工程、城乡三级养老服务网络、公益创投；
- **但不能证明**：生命故事服务已经天然属于这些项目的采购范围。

### 4.6 ToG 进入路线推断

```sql
SELECT
  route AS 路线,
  entry_scene AS 进入场景,
  likely_counterparty AS 可能对手方,
  possible_budget_path AS 可能预算路径,
  priority AS 优先级,
  recommended_next_step AS 建议下一步,
  boundary AS 证据边界
FROM tog_opportunity_map
ORDER BY
  CASE priority WHEN 'HIGH' THEN 1 WHEN 'MEDIUM_HIGH' THEN 2 WHEN 'MEDIUM' THEN 3 ELSE 4 END;
```

**查询结果**

| 路线 | 进入场景 | 可能对手方 | 可能预算路径 | 优先级 | 建议下一步 | 证据边界 |
| --- | --- | --- | --- | --- | --- | --- |
| 养老机构B2B | 养老机构/康养社区 | 机构负责人/运营负责人 | 机构文化与服务预算/项目预算 | HIGH | 先做标准产品和真实UAT；采购链相对短 | 不代表所有机构有预算 |
| B2B2G | 社工机构/养老运营商 | 已入围/有政府项目经验的社会组织或运营商 | 其政府项目合同预算 | HIGH | 早期最现实的To G切入：作为工具/子服务嵌入已有承接方 | 需明确数据责任、成果归属、分包/采购合规 |
| 社区To G | 民政局/街道/社区 | 民政养老条线、街道办、社区项目负责人 | 政府购买服务/公益创投/民生项目 | MEDIUM_HIGH | 包装成‘长者生命故事+代际共融+社区文化/治理’服务包；先做小型项目 | 必须逐地核对购买目录、预算与绩效指标 |
| 数字治理平台合作 | 地方民政数字养老平台/平台服务商 | 平台运营方/民政信息化 | 信息化/运营服务采购 | MEDIUM | 后期提供生命故事生产、审核、留痕模块或API | 当前没有证据证明可接入现有平台，属于后期机会 |

**分析结论**

- **路线 A（养老机构 B2B）**：仍然是最直接的商业验证路径，用户和采购链更短；
- **路线 C（B2B2G）**：目前最值得优先验证的 To G 过渡路线。由已经承接政府项目的社工机构/养老运营商负责政府关系和资质，忆路同行提供访谈辅助、事实结构化、审核、故事生产、项目进度、成果和验收数据；
- **路线 B（社区直接 To G）**：可能的包装不是「AI 回忆录软件」，而是「长者生命故事 + 代际共融 + 社区文化/治理的数字化服务项目」；难点在于项目预算、采购流程、绩效指标、数据与成果归属。

---

## 五、结论与证据边界

### 5.1 当前可以支持的结论

1. **服务对象规模持续扩大**：2019—2025 年全国 60 岁以上人口从 2.54 亿增至 3.23 亿，CAGR 4.12%。
2. **养老供给结构转型**：总床位回落、护理型床位占比提升，行业从「铺床位」转向「提质量」。
3. **机构与社区都是可验证入口**：
   - 机构侧：真实存在生命故事项目，人工流程重，AI 有降复杂度潜力；
   - 社区侧：社区养老网络规模化，已有真实生命故事项目，组织协同成本高。
4. **To G 存在制度基础**：政府购买服务、社区嵌入式服务、三级养老网络等机制提供了「政府组织 + 社会力量承接」的路径。
5. **B2B2G 是最现实的早期 To G 切入点**：通过已有政府项目承接方进入，比直接投标更可行。

### 5.2 当前不能支持的结论

1. 社区设施数量 = 潜在客户数量 / 采购单位数量；
2. 政府一定会采购忆路同行；
3. 生命故事已经是浙江现行政府购买服务目录的独立条目；
4. 养老财政资金可直接计入忆路同行市场规模；
5. `tog_opportunity_map` 中的路径排序已经被商业结果验证；
6. AI 一定比非 AI 更快更好（绝大多数项目 AI 状态为 `UNKNOWN`）。

---

## 六、下一步验证计划

要把「有政策入口」升级成「知道怎么卖、卖给谁、按什么验收」，下一步应做田野验证：

1. **访谈 2–3 位街道/社区养老负责人**  
   了解实际立项流程、预算来源、验收关注点。

2. **访谈 1–2 家承接政府项目的社工/养老运营商**  
   了解投标、交付、绩效结算方式。

3. **收集 3–5 份真实采购文件**  
   聚焦养老、老年文化、社会工作类政府购买服务项目。

4. **拆解采购文件**  
   重点提取：采购主体、预算金额、评分标准、服务指标、验收方式。

5. **反推 To G 最小产品与报价**  
   根据采购要求，确定忆路同行 To G 版需要：
   - 项目批次管理；
   - 服务对象与授权管理；
   - 多角色协同；
   - 过程留痕；
   - 服务数量统计；
   - 质量审核；
   - 满意度；
   - 项目验收与绩效报表。

---

## 附录：核心可视化索引

| 图表 | 文件 | 说明 |
| --- | --- | --- |
| 全国老龄化趋势 | `assets/01_aging_population_trend.png` | 2019—2025 年 60+ 人口与占比 |
| 心理需求背景 | `assets/02_psychological_need_background.png` | 机构老人心理/情绪需求证据 |
| 供给者格局 | `assets/03_provider_landscape.png` | 生命故事项目供给者类型分布 |
| 披露周期案例 | `assets/04_disclosed_duration_cases.png` | 项目制作周期分布 |
| 政策资金趋势 | `assets/05_policy_funding_trend.png` | 养老服务财政补贴变化 |
| 社区设施趋势 | `assets/06_community_facilities_trend.png` | 2021—2024 社区养老设施变化 |

---

*报告生成时间：2026-08-25*  
*数据截止日期：2026-08-15（V4 Final Validation）*  
*数据库文件：`yilu_sql_product_evidence_v4_community_tog.db`*
