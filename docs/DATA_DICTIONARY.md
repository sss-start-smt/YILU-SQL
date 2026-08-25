# 数据字典 V2｜口径修正版

## 1. 证据等级

### evidence_level
- **A**：政府官方统计、公报、大学官方一手项目数据
- **B**：政府官方转载 / 主流媒体 / 官方媒体，数据可追到明确主体
- **C**：行业调查、媒体个案、案例观察，不可直接外推总体
- **D**：用户整理/二手信息，缺原始页面或原始研究

### verification_status
可进入核心结论的“已核验”状态仅包括：
- `VERIFIED_PRIMARY`
- `VERIFIED_OFFICIAL_REPRINT`
- `VERIFIED_MIRROR`
- `VERIFIED_SECONDARY`

以下状态**不能**视为已核验：
- `USER_PROVIDED_EXACT_URL`：只有精确链接，尚未二次核验
- `TO_VERIFY_EXACT_PAGE`
- `TO_VERIFY`

SQLite 中提供 `v_core_sources` 视图，避免每次手写口径。

---

## 2. 全国时间序列的可比性

### national_aging_population
新增：
- `comparable_with_previous_year`
- `comparability_note`

规则：
- 2020 是第七次人口普查时点，不能与2019年末做严格同比；
- 2021年末与2020普查时点也不做严格同比；
- 2022以后相邻年份均为年末统计，可做同比观察。

### national_eldercare_supply
新增相同字段。
- 2019社区设施分类表达与2020以后不同；
- 2019→2020设施数量不能简单解释为纯增长。

---

## 3. 浙江2024护理员指标

原数据同时给出：
- 持证养老护理员：3.52万人
- 60+户籍老人：1405.01万人
- 报告指标：每万老年人口持证护理员24.65人

直接用前两项推导约为25.05人/万老人，并不等于24.65。

因此 V2 不再只保留一个模糊字段，而是并列保存：
- `caregivers_per_10k_elderly_reported`
- `caregivers_per_10k_elderly_derived`
- `caregiver_rate_consistency_flag`
- `caregiver_rate_scope_note`

当前标记：`NEEDS_SCOPE_CHECK`。正式解释前需核对官方分母或统计时点。

---

## 4. 浙江城市表的分母边界

### zhejiang_city_resources_2025_to_verify
仅可用于：
- 机构数排名
- 床位数排名
- 民办机构占比
- 民办床位占比
- 单机构平均床位

不能直接计算“每万老人床位”。

### zhejiang_city_population_2024
这里是**全体常住人口**，不是老年人口。

因此跨表最多做：
> 2025养老床位 / 2024全体常住人口

而且必须明确标为跨年、探索性指标，不能命名为“每万老人床位”。

---

## 5. memory_projects 不再把不同业务口径塞在一列

### memory_projects
现在只保存项目级属性：
- 项目名称、地区、机构类型
- 已披露访谈次数
- 制作周期
- AI使用状态
- 人工参与
- 来源与核验状态

### ai_usage_status
取值：
- `YES`：公开材料明确说明用了AI
- `NO`：公开材料明确说明未使用AI
- `UNKNOWN`：公开材料不足以判断

**UNKNOWN 不能当作 NO。**

当前公开材料中，仅“憶镜AI回忆录”明确记为 `YES`；其余项目没有证据证明“未使用AI”，因此记 `UNKNOWN`。

---

## 6. 服务人数改为独立表

### memory_project_people

字段：
- `people_count`
- `service_stage`

常见 stage：
- `MEMOIR_COMPLETED`
- `AUDIO_ARCHIVE_CREATED`
- `INTERVIEWED`
- `STORY_COLLECTION_PARTICIPANT`
- `CONTACTED`
- `SERVICE_AGREEMENT`

例如：
- 8位已完成回忆录
- 30位达成服务协议

不能相加后说“服务38人”，因为业务阶段不同。

---

## 7. 产出改为独立表

### memory_project_outputs

字段：
- `output_type`
- `output_count`
- `unit`

例如：
- 700份个人电子回忆录
- 5本成果集
- 30部纪录片

必须按 `output_type` 分组，不能直接做一个总和。

---

## 8. 制作周期

新增：
- `duration_basis`
- `duration_comparability`

### duration_basis
- `REPORTED_RANGE`：来源直接报告范围
- `APPROX_CONVERTED`：把“半个月/近半年/三年多”等文本换算为近似天数
- `NOT_DISCLOSED`

### duration_comparability
- `COMPARABLE_CASE`：可用于较严格的案例周期对比
- `EXPLORATORY_ONLY`：只用于探索性排序
- `NOT_AVAILABLE`

不要把所有已披露周期直接求平均。

---

## 9. 市场证据中的不等号/边界值

### market_evidence
新增：
- `comparison_operator`
- `value_type`

例如“真正拥有回忆录的比例不到3%”保存为：
- `comparison_operator = '<'`
- `value_numeric = 3`
- `value_type = 'upper_bound'`

图表/报告应展示为“<3%”，不能画成“=3%”。

---

## 10. 仍然不能做的分析

V2 修正后依然没有用户级行为数据，因此不能声称：
- 哪类老人更容易流失
- 哪种追问更有效
- 第几次访谈事实密度最高
- AI平均节省多少机构工时
- 老人付费转化率是多少

这些必须等待 D12+ 真实运行/UAT数据。

---

# V3 新增｜产品证据链表

## `psychological_need_evidence`

用于记录养老机构心理/情绪需求背景和机构服务能力缺口。

关键字段：

- `metric`：原报告指标
- `value_numeric` / `unit`
- `institution_count` / `resident_count`：样本范围
- `evidence_role`：`psychological_need_background / cognitive_context / institution_service_demand / institution_capacity_gap`
- `interpretation_boundary`：该指标能够支持到哪一步，防止把“心理需求背景”误写成“忆路同行治疗效果”

## `policy_funding_evidence`

用于记录老年福利和养老服务资金环境。

关键字段：

- `elderly_welfare_funds_100m`
- `eldercare_service_funds_100m`
- `evidence_role = PUBLIC_FUNDING_ENVIRONMENT`
- `interpretation_boundary`：明确这些资金不能直接当作忆路同行 TAM / 可采购预算

## V3 核心视图

- `v_product_core_sources`
- `v_psychological_need_core`
- `v_policy_funding_core`

V3 作品正文只使用 A/B 且 VERIFIED 的数据作为核心结论。

---

# V4 新增｜社区与 To G 数据层

## `community_service_network`

用于记录社区养老服务网络的规模、组织层级和数字化运营触点。

关键字段：
- `geography` / `admin_level`：全国、省、市、区县
- `year`：统计年份
- `metric` / `value_numeric` / `unit`：原始指标和值
- `service_layer`：社区养老设施、街道/乡镇、村/社区、数字养老平台等
- `evidence_role`：规模、渠道、组织、协同、监管等证据角色
- `source_id`：回连来源登记表

使用边界：
- 设施/中心数量只能支持“服务网络规模和触点存在”；
- 不能把设施数量直接视为客户数、采购单位数或生命故事服务需求量；
- 不同年份、不同层级指标必须分别解释，不做未经口径校准的简单总和。

## `tog_policy_procurement_evidence`

用于记录社区/养老相关的政府购买服务、委托运营、政策网络和绩效管理证据。

关键字段：
- `policy_or_mechanism`
- `evidence_category`
- `likely_public_actor`
- `funding_or_procurement_mode`
- `what_it_supports`
- `interpretation_boundary`
- `relevance_level`

使用边界：
- 证明“存在可研究的 To G 制度路径”，不等于忆路同行已被列入采购目录；
- 政策资金、养老服务资金不能直接作为忆路同行 TAM；
- 浙江2026政府购买服务目录为现行目录，但具体生命故事服务仍需匹配地方目录、预算、项目需求与采购程序。

## `community_life_story_cases`

用于记录社区场景中已经发生的生命故事/口述史服务案例。

关键字段：
- `delivery_model`
- `elderly_participants`
- `activity_count`
- `volunteer_person_times`
- `volunteer_hours`
- `funding_model`
- `community_value`

使用边界：
- 东丽社区的约800志愿小时是项目整体志愿投入，包含招募、培训、活动、走访、采写、组织等，不等于单本回忆录制作工时；
- 案例可证明场景存在，不能推导全国社区普遍需求或采购意愿。

## `tog_opportunity_map`

这是**分析推断表，不是事实表**。

`claim_type` 固定标记为 `INFERENCE`，用于把公开证据转成下一轮商业验证假设：
- 养老机构 B2B
- 社区 To G
- B2B2G（社工机构/养老运营商）
- 数字治理平台合作

推荐验证顺序：
> 养老机构 B2B → 社工/养老运营商 B2B2G → 小型社区项目 To G → 直接政府采购验证。

该顺序必须通过真实采购人、街道/社区负责人、承接政府项目的社会组织继续验证。

## V4 核心视图

- `v_community_network_core`
- `v_tog_policy_core`
- `v_community_life_story_core`
- `v_product_core_sources`

核心作品结论仍只使用 A/B 且已核验的来源；`tog_opportunity_map` 只作为策略假设展示。
