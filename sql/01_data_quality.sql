-- 01 数据质量检查 V2
-- 原则：先确认“口径能否比较”，再做计算。

-- 1. 各表行数
SELECT 'national_aging_population' AS table_name, COUNT(*) AS row_count FROM national_aging_population
UNION ALL SELECT 'national_eldercare_supply', COUNT(*) FROM national_eldercare_supply
UNION ALL SELECT 'zhejiang_city_resources_2025_to_verify', COUNT(*) FROM zhejiang_city_resources_2025_to_verify
UNION ALL SELECT 'memory_projects', COUNT(*) FROM memory_projects
UNION ALL SELECT 'memory_project_people', COUNT(*) FROM memory_project_people
UNION ALL SELECT 'memory_project_outputs', COUNT(*) FROM memory_project_outputs
UNION ALL SELECT 'market_evidence', COUNT(*) FROM market_evidence;

-- 2. 来源证据等级与核验状态
SELECT evidence_level, verification_status, COUNT(*) AS source_count
FROM sources
GROUP BY evidence_level, verification_status
ORDER BY evidence_level, verification_status;

-- 3. 真正可进入核心结论的来源
-- 注意：USER_PROVIDED_EXACT_URL 不算“已核验”。
SELECT source_id, title, evidence_level, verification_status
FROM v_core_sources
ORDER BY evidence_level, source_id;

-- 4. 生命记忆项目：AI使用状态
SELECT ai_usage_status, COUNT(*) AS project_count
FROM memory_projects
GROUP BY ai_usage_status;

-- 5. 检查是否有人把“未知AI使用”误当成非AI
SELECT project_id, project_name, ai_usage_status, source_id
FROM memory_projects
WHERE ai_usage_status NOT IN ('YES','NO','UNKNOWN')
   OR ai_usage_status IS NULL;

-- 6. 服务人数按业务阶段检查，禁止直接跨阶段求和
SELECT service_stage, COUNT(*) AS metric_rows, SUM(people_count) AS disclosed_people_count
FROM memory_project_people
GROUP BY service_stage
ORDER BY service_stage;

-- 7. 产出必须按 output_type 分组，禁止把“回忆录/合集/纪录片”直接相加
SELECT output_type, SUM(output_count) AS disclosed_output_count, MIN(unit) AS unit
FROM memory_project_outputs
GROUP BY output_type
ORDER BY output_type;

-- 8. 制作周期口径检查
SELECT project_name, duration_min_days, duration_max_days, duration_basis,
       duration_comparability, evidence_level, verification_status
FROM memory_projects
WHERE duration_min_days IS NOT NULL
ORDER BY duration_comparability, project_name;

-- 9. 浙江护理员指标口径一致性
SELECT
  certified_caregivers_10k,
  registered_60_plus_10k,
  caregivers_per_10k_elderly_reported,
  caregivers_per_10k_elderly_derived,
  caregiver_rate_consistency_flag,
  caregiver_rate_scope_note
FROM zhejiang_eldercare_2024;

-- 10. 浙江11市待核验表：逻辑异常
SELECT *
FROM zhejiang_city_resources_2025_to_verify
WHERE private_institutions > institutions
   OR private_beds_10k > beds_10k
   OR institutions <= 0
   OR beds_10k <= 0;

-- 11. 浙江城市人口分母不能用于“每万老人床位”
SELECT city, resident_population_10k, population_type, elderly_population_available, metric_use_note
FROM zhejiang_city_population_2024
WHERE elderly_population_available = 0;

-- 12. 全国时间序列口径断点
SELECT year, statistical_time_basis, comparable_with_previous_year, comparability_note
FROM national_aging_population
WHERE comparable_with_previous_year = 0
ORDER BY year;

SELECT year, comparable_with_previous_year, comparability_note
FROM national_eldercare_supply
WHERE comparable_with_previous_year = 0
ORDER BY year;

-- 13. 市场证据：边界值/待核验项
SELECT metric, comparison_operator, value_numeric, unit, value_type,
       evidence_level, verification_status, notes
FROM market_evidence
ORDER BY evidence_level, metric_id;

-- V4 社区/To G 质量检查
SELECT 'community_service_network' AS table_name,
       COUNT(*) AS rows,
       SUM(CASE WHEN source_id IS NULL THEN 1 ELSE 0 END) AS missing_source
FROM community_service_network
UNION ALL
SELECT 'tog_policy_procurement_evidence',
       COUNT(*),
       SUM(CASE WHEN source_id IS NULL THEN 1 ELSE 0 END)
FROM tog_policy_procurement_evidence
UNION ALL
SELECT 'community_life_story_cases',
       COUNT(*),
       SUM(CASE WHEN source_id IS NULL THEN 1 ELSE 0 END)
FROM community_life_story_cases;

-- To G分析必须把官方证据和分析推断分开
SELECT route_id, route, claim_type, boundary
FROM tog_opportunity_map
WHERE claim_type <> 'INFERENCE';

-- 未核验社区生命故事案例不得进入核心社区案例视图
SELECT *
FROM community_life_story_cases
WHERE verification_status NOT LIKE 'VERIFIED%';
