-- 02 核心 SQL 分析示例 V2

-- Q1 全国老龄人口趋势：只在“与上一年可比较”时计算严格同比
WITH t AS (
  SELECT
    year,
    population_60_plus_10k,
    share_60_plus_pct,
    statistical_time_basis,
    comparable_with_previous_year,
    comparability_note,
    LAG(population_60_plus_10k) OVER (ORDER BY year) AS prev_60,
    LAG(share_60_plus_pct) OVER (ORDER BY year) AS prev_share
  FROM national_aging_population
)
SELECT
  year,
  population_60_plus_10k,
  share_60_plus_pct,
  statistical_time_basis,
  comparable_with_previous_year,
  CASE WHEN comparable_with_previous_year = 1
       THEN ROUND(population_60_plus_10k - prev_60, 1) END AS strict_yoy_add_60_plus_10k,
  CASE WHEN comparable_with_previous_year = 1
       THEN ROUND((population_60_plus_10k / prev_60 - 1) * 100, 2) END AS strict_yoy_growth_pct,
  CASE WHEN comparable_with_previous_year = 1
       THEN ROUND(share_60_plus_pct - prev_share, 2) END AS strict_share_change_pp,
  comparability_note
FROM t
ORDER BY year;

-- Q2 2019-2025 CAGR：作为长期趋势描述，不当作逐年严格同比
SELECT
  ROUND((POWER(
    (SELECT population_60_plus_10k FROM national_aging_population WHERE year=2025) /
    (SELECT population_60_plus_10k FROM national_aging_population WHERE year=2019),
    1.0/6
  ) - 1) * 100, 2) AS cagr_2019_2025_pct,
  '2020为普查时点；CAGR仅作长周期趋势观察' AS caveat;

-- Q3 同年养老床位/60+人口（2020仍需注意人口时点与供给年末口径差异）
SELECT
  p.year,
  p.population_60_plus_10k,
  s.total_beds_10k,
  ROUND(s.total_beds_10k / p.population_60_plus_10k * 1000, 2) AS beds_per_1000_60_plus,
  p.statistical_time_basis,
  CASE WHEN p.year=2020 THEN '2020人口为普查时点，谨慎解释'
       ELSE '同年指标比值' END AS caveat
FROM national_aging_population p
JOIN national_eldercare_supply s USING(year)
ORDER BY p.year;

-- Q4 养老供给结构
SELECT
  year,
  total_beds_10k,
  institution_beds_10k,
  community_beds_10k,
  ROUND(community_beds_10k / total_beds_10k * 100, 2) AS community_bed_share_pct,
  nursing_bed_share_pct
FROM national_eldercare_supply
ORDER BY year;

-- Q5 只在两张时间序列都可同比时寻找“老人增长但床位下降”
WITH x AS (
 SELECT
   p.year,
   p.population_60_plus_10k,
   s.total_beds_10k,
   p.comparable_with_previous_year AS pop_comp,
   s.comparable_with_previous_year AS supply_comp,
   LAG(p.population_60_plus_10k) OVER (ORDER BY p.year) AS prev_pop,
   LAG(s.total_beds_10k) OVER (ORDER BY p.year) AS prev_beds
 FROM national_aging_population p
 JOIN national_eldercare_supply s USING(year)
)
SELECT year,
       ROUND(population_60_plus_10k-prev_pop,1) AS elderly_add_10k,
       ROUND(total_beds_10k-prev_beds,1) AS beds_change_10k
FROM x
WHERE pop_comp = 1
  AND supply_comp = 1
  AND population_60_plus_10k > prev_pop
  AND total_beds_10k < prev_beds;

-- Q6 浙江11市民办参与度排名（探索性；2025资源原表仍待核验）
SELECT
  city,
  institutions,
  private_institutions,
  private_institution_share_pct,
  beds_10k,
  private_bed_share_pct,
  beds_per_institution,
  verification_status
FROM zhejiang_city_resources_2025_to_verify
ORDER BY private_institution_share_pct DESC;

-- Q7 只能计算“每万全体常住人口床位”，不能叫每万老人床位
SELECT
  r.city,
  r.year AS resource_year,
  p.year AS population_year,
  r.beds_10k,
  p.resident_population_10k,
  ROUND(r.beds_10k / p.resident_population_10k * 10000, 2) AS beds_per_10k_total_residents,
  '跨年探索：2025资源 / 2024常住总人口；不可解释为每万老人床位' AS caveat
FROM zhejiang_city_resources_2025_to_verify r
JOIN zhejiang_city_population_2024 p USING(city)
ORDER BY beds_per_10k_total_residents DESC;

-- Q8 生命记忆项目供给类型：只统计项目数
SELECT organization_type, COUNT(*) AS project_count
FROM memory_projects
GROUP BY organization_type
ORDER BY project_count DESC, organization_type;

-- Q9 已披露服务人数：必须按 service_stage 分层，不做跨阶段总和
SELECT
  p.project_name,
  pp.service_stage,
  pp.people_count,
  p.evidence_level,
  p.verification_status
FROM memory_project_people pp
JOIN memory_projects p USING(project_id)
ORDER BY pp.service_stage, pp.people_count DESC;

-- Q10 各类产出：按 output_type 分组
SELECT
  output_type,
  unit,
  SUM(output_count) AS disclosed_output_count,
  COUNT(DISTINCT project_id) AS project_count
FROM memory_project_outputs
GROUP BY output_type, unit
ORDER BY disclosed_output_count DESC;

-- Q11 制作周期：只展示口径，不直接把所有项目混成一个平均值
SELECT
  project_name,
  duration_min_days,
  duration_max_days,
  duration_basis,
  duration_comparability,
  evidence_level,
  verification_status
FROM memory_projects
WHERE duration_min_days IS NOT NULL
ORDER BY duration_comparability, duration_min_days;

-- Q12 AI使用状态：未知不能当成非AI
SELECT ai_usage_status, COUNT(*) AS project_count
FROM memory_projects
GROUP BY ai_usage_status;

-- Q13 如果要看“可比较的已披露周期案例”，严格过滤
SELECT
  project_name,
  ai_usage_status,
  duration_min_days,
  duration_max_days,
  duration_basis,
  evidence_level,
  verification_status
FROM memory_projects
WHERE duration_min_days IS NOT NULL
  AND duration_comparability = 'COMPARABLE_CASE'
  AND evidence_level IN ('A','B')
  AND verification_status IN (
    'VERIFIED_PRIMARY',
    'VERIFIED_OFFICIAL_REPRINT',
    'VERIFIED_MIRROR',
    'VERIFIED_SECONDARY'
  );

-- Q14 市场证据：保留比较符与值类型，避免把“<3%”误画成“=3%”
SELECT
  metric,
  comparison_operator,
  value_numeric,
  unit,
  value_type,
  evidence_level,
  verification_status,
  notes
FROM market_evidence
ORDER BY evidence_level, metric_id;

-- Q15 核心来源质量矩阵
SELECT source_type, evidence_level, verification_status, COUNT(*) AS n
FROM v_core_sources
GROUP BY source_type, evidence_level, verification_status
ORDER BY evidence_level, n DESC;
