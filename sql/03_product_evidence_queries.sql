-- 03 产品证据链 SQL V3
-- 目标：围绕“为什么做忆路同行”而不是泛养老行业分析。

-- Q1 目标场景是否足够大：老龄人口与机构供给
SELECT p.year,
       p.population_60_plus_10k,
       p.share_60_plus_pct,
       s.facilities_10k,
       s.total_beds_10k
FROM national_aging_population p
LEFT JOIN national_eldercare_supply s USING(year)
WHERE p.year >= 2021
ORDER BY p.year;

-- Q2 心理/情绪需求背景：只作为潜在需求背景，不推导产品疗效
SELECT metric, value_numeric, unit, institution_count, resident_count, evidence_role,
       interpretation_boundary
FROM v_psychological_need_core
ORDER BY evidence_id;

-- Q3 机构心理服务能力缺口
SELECT metric, value_numeric, unit, interpretation_boundary
FROM v_psychological_need_core
WHERE evidence_role IN ('institution_service_demand','institution_capacity_gap');

-- Q4 生命故事服务供给者是谁
SELECT organization_type, COUNT(*) AS project_count
FROM memory_projects
GROUP BY organization_type
ORDER BY project_count DESC, organization_type;

-- Q5 已披露服务规模：不同阶段绝不混加
SELECT p.project_name, pp.service_stage, pp.people_count,
       p.organization_type, p.evidence_level, p.verification_status
FROM memory_project_people pp
JOIN memory_projects p USING(project_id)
ORDER BY pp.service_stage, pp.people_count DESC;

-- Q6 访谈/生产流程摩擦：有明确访谈次数或周期的案例
SELECT project_name, organization_type, interview_sessions_per_elder,
       duration_min_days, duration_max_days, duration_basis,
       ai_usage_status, evidence_level, verification_status
FROM memory_projects
WHERE interview_sessions_per_elder IS NOT NULL
   OR duration_min_days IS NOT NULL
ORDER BY COALESCE(duration_min_days, 999999), project_name;

-- Q7 AI效率机会：只展示明确AI案例与个案证据，不做AI vs 非AI因果
SELECT project_name, duration_min_days, duration_max_days, ai_usage_status, notes
FROM memory_projects
WHERE ai_usage_status='YES';

SELECT metric, comparison_operator, value_numeric, unit, evidence_level,
       verification_status, notes
FROM market_evidence
WHERE metric_id='ME05';

-- Q8 政策与支付环境：养老领域存在资金投入，但不等于忆路同行可直接获得预算
SELECT year, elderly_welfare_funds_100m, eldercare_service_funds_100m,
       evidence_level, verification_status, interpretation_boundary
FROM v_policy_funding_core
ORDER BY year;

-- Q9 2021-2024养老服务资金增长观察（不能解释为忆路同行TAM）
WITH x AS (
 SELECT year, eldercare_service_funds_100m,
        LAG(eldercare_service_funds_100m) OVER(ORDER BY year) AS prev
 FROM v_policy_funding_core
)
SELECT year, eldercare_service_funds_100m,
       CASE WHEN prev IS NOT NULL THEN ROUND((eldercare_service_funds_100m/prev-1)*100,2) END AS yoy_pct
FROM x
ORDER BY year;

-- Q10 证据等级矩阵：核心结论主要依赖A/B VERIFIED
SELECT evidence_level, verification_status, COUNT(*) AS source_count
FROM sources
GROUP BY evidence_level, verification_status
ORDER BY evidence_level, verification_status;
