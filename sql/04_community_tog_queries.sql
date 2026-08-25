-- V4 社区 × To G 专项分析
-- 目标：验证社区是否是第二进入场景，以及政府购买/项目制是否存在制度路径。
-- 注意：这些SQL不能证明忆路同行已经获得政府采购资格或采购意愿。

-- Q1. 全国社区养老设施网络 2021-2024 变化
WITH t AS (
  SELECT
    year,
    value_numeric AS community_facilities_10k,
    LAG(value_numeric) OVER (ORDER BY year) AS prev_value
  FROM v_community_network_core
  WHERE geography='全国'
    AND metric='社区养老服务机构和设施'
)
SELECT
  year,
  community_facilities_10k,
  ROUND(
    CASE WHEN prev_value IS NOT NULL
      THEN (community_facilities_10k / prev_value - 1) * 100
    END, 2
  ) AS yoy_pct
FROM t
ORDER BY year;

-- Q2. 2024 全国/浙江社区服务触点
SELECT
  geography,
  metric,
  value_numeric,
  unit,
  service_layer,
  evidence_role
FROM v_community_network_core
WHERE year=2024
  AND geography IN ('全国','浙江')
ORDER BY geography, service_layer, metric;

-- Q3. 杭州社区/数字养老网络：可作为To G本地场景背景，不代表直接可接入
SELECT
  year,
  metric,
  value_numeric,
  unit,
  service_layer,
  notes
FROM v_community_network_core
WHERE geography='杭州'
ORDER BY year, community_metric_id;

-- Q4. 已核验的社区生命故事案例
SELECT
  project_name,
  location,
  delivery_model,
  elderly_participants,
  activity_count,
  volunteer_person_times,
  volunteer_hours,
  output_type,
  funding_model,
  community_value
FROM v_community_life_story_core
ORDER BY year, project_name;

-- Q5. 东丽社区：人工组织成本线索
SELECT
  project_name,
  elderly_participants,
  volunteer_person_times,
  volunteer_hours,
  ROUND(volunteer_hours / NULLIF(elderly_participants,0), 1) AS volunteer_hours_per_elder_observed
FROM v_community_life_story_core
WHERE community_case_id='CLC01';
-- 上述约40小时/老人只是“志愿服务总小时÷老人数量”的观察性比值，
-- 包含活动、组织、采访、编辑等全部志愿工时，不能当作单本回忆录制作工时。

-- Q6. To G 制度与采购证据
SELECT
  geography,
  year,
  policy_or_mechanism,
  evidence_category,
  likely_public_actor,
  funding_or_procurement_mode,
  what_it_supports,
  relevance_level,
  interpretation_boundary
FROM v_tog_policy_core
ORDER BY
  CASE relevance_level WHEN 'HIGH' THEN 1 WHEN 'MEDIUM_HIGH' THEN 2 ELSE 3 END,
  year DESC;

-- Q7. 产品路线图（分析推断，不是政策事实）
SELECT
  route,
  entry_scene,
  likely_counterparty,
  possible_budget_path,
  priority,
  recommended_next_step,
  boundary
FROM tog_opportunity_map
ORDER BY
  CASE priority WHEN 'HIGH' THEN 1 WHEN 'MEDIUM_HIGH' THEN 2 WHEN 'MEDIUM' THEN 3 ELSE 4 END;

-- Q8. 当前政府购买目录的“邻近条目”不是直接准入证明
SELECT
  policy_or_mechanism,
  what_it_supports,
  interpretation_boundary
FROM tog_policy_procurement_evidence
WHERE evidence_id IN ('TG05','TG06');
