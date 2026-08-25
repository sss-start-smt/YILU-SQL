CREATE DATABASE IF NOT EXISTS yilu_product_evidence_v4 DEFAULT CHARACTER SET utf8mb4;
USE yilu_product_evidence_v4;

CREATE TABLE sources (
  source_id VARCHAR(80) PRIMARY KEY,
  title VARCHAR(500) NOT NULL,
  publisher VARCHAR(255),
  source_type VARCHAR(100),
  publication_date VARCHAR(40),
  source_url TEXT,
  evidence_level CHAR(1),
  verification_status VARCHAR(80),
  notes TEXT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE national_aging_population (
  year INT PRIMARY KEY,
  population_60_plus_10k DECIMAL(12,2),
  share_60_plus_pct DECIMAL(6,2),
  population_65_plus_10k DECIMAL(12,2),
  share_65_plus_pct DECIMAL(6,2),
  statistical_time_basis VARCHAR(80),
  source_id VARCHAR(80),
  scope_note TEXT,
  comparable_with_previous_year TINYINT,
  comparability_note TEXT,
  CONSTRAINT fk_pop_source_v2 FOREIGN KEY (source_id) REFERENCES sources(source_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE national_eldercare_supply (
  year INT PRIMARY KEY,
  facilities_10k DECIMAL(10,2),
  total_beds_10k DECIMAL(10,2),
  registered_institutions_10k DECIMAL(10,2),
  institution_beds_10k DECIMAL(10,2),
  community_facilities_10k DECIMAL(10,2),
  community_beds_10k DECIMAL(10,2),
  nursing_bed_share_pct DECIMAL(6,2),
  institution_year_end_service_people_10k DECIMAL(10,2),
  source_id VARCHAR(80),
  scope_note TEXT,
  comparable_with_previous_year TINYINT,
  comparability_note TEXT,
  CONSTRAINT fk_supply_source_v2 FOREIGN KEY (source_id) REFERENCES sources(source_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE memory_projects (
  project_id VARCHAR(20) PRIMARY KEY,
  project_name VARCHAR(255) NOT NULL,
  city VARCHAR(100),
  province VARCHAR(100),
  start_year INT,
  organization_type VARCHAR(100),
  interviews DECIMAL(12,2),
  duration_min_days DECIMAL(12,2),
  duration_max_days DECIMAL(12,2),
  duration_basis VARCHAR(60),
  duration_comparability VARCHAR(60),
  ai_usage_status VARCHAR(20),
  human_involvement_status VARCHAR(20),
  interview_sessions_per_elder DECIMAL(8,2),
  source_id VARCHAR(80),
  evidence_level CHAR(1),
  verification_status VARCHAR(80),
  notes TEXT,
  CONSTRAINT fk_mp_source_v2 FOREIGN KEY (source_id) REFERENCES sources(source_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE memory_project_people (
  people_metric_id VARCHAR(30) PRIMARY KEY,
  project_id VARCHAR(20) NOT NULL,
  people_count DECIMAL(12,2) NOT NULL,
  service_stage VARCHAR(80) NOT NULL,
  count_basis VARCHAR(80),
  source_id VARCHAR(80),
  notes TEXT,
  CONSTRAINT fk_people_project_v2 FOREIGN KEY (project_id) REFERENCES memory_projects(project_id),
  CONSTRAINT fk_people_source_v2 FOREIGN KEY (source_id) REFERENCES sources(source_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE memory_project_outputs (
  output_metric_id VARCHAR(30) PRIMARY KEY,
  project_id VARCHAR(20) NOT NULL,
  output_type VARCHAR(80) NOT NULL,
  output_count DECIMAL(12,2) NOT NULL,
  unit VARCHAR(20),
  source_id VARCHAR(80),
  notes TEXT,
  CONSTRAINT fk_output_project_v2 FOREIGN KEY (project_id) REFERENCES memory_projects(project_id),
  CONSTRAINT fk_output_source_v2 FOREIGN KEY (source_id) REFERENCES sources(source_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE market_evidence (
  metric_id VARCHAR(20) PRIMARY KEY,
  metric VARCHAR(255) NOT NULL,
  value_numeric DECIMAL(14,4),
  unit VARCHAR(80),
  year INT,
  geography VARCHAR(100),
  evidence_type VARCHAR(100),
  evidence_level CHAR(1),
  verification_status VARCHAR(80),
  source_id VARCHAR(80),
  notes TEXT,
  comparison_operator VARCHAR(10),
  value_type VARCHAR(40),
  CONSTRAINT fk_market_source_v2 FOREIGN KEY (source_id) REFERENCES sources(source_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 浙江省级/城市表字段较多，建议直接按 SQLite 00_schema.sql 同名字段建立；
-- 导入顺序：sources → population/supply → memory_projects → people/outputs → market_evidence。

-- V3: 心理/情绪需求背景证据
CREATE TABLE IF NOT EXISTS psychological_need_evidence (
  evidence_id VARCHAR(32) PRIMARY KEY,
  metric VARCHAR(255) NOT NULL,
  value_numeric DECIMAL(12,2),
  unit VARCHAR(32),
  report_year INT,
  scope VARCHAR(255),
  institution_count INT,
  resident_count INT,
  evidence_role VARCHAR(64),
  evidence_level VARCHAR(8),
  verification_status VARCHAR(64),
  source_id VARCHAR(128),
  interpretation_boundary TEXT
);

-- V3: 政策与支付环境
CREATE TABLE IF NOT EXISTS policy_funding_evidence (
  year INT PRIMARY KEY,
  elderly_welfare_funds_100m DECIMAL(12,2),
  eldercare_service_funds_100m DECIMAL(12,2),
  unit VARCHAR(32),
  evidence_level VARCHAR(8),
  verification_status VARCHAR(64),
  source_id VARCHAR(128),
  evidence_role VARCHAR(64),
  interpretation_boundary TEXT
);


-- V4: 社区服务网络
CREATE TABLE IF NOT EXISTS community_service_network (
  community_metric_id VARCHAR(32) PRIMARY KEY,
  geography VARCHAR(100),
  admin_level VARCHAR(40),
  year INT,
  metric VARCHAR(255),
  value_numeric DECIMAL(14,2),
  unit VARCHAR(40),
  service_layer VARCHAR(100),
  evidence_role VARCHAR(100),
  source_id VARCHAR(128),
  notes TEXT
);

-- V4: To G 政策/采购证据
CREATE TABLE IF NOT EXISTS tog_policy_procurement_evidence (
  evidence_id VARCHAR(32) PRIMARY KEY,
  geography VARCHAR(100),
  year INT,
  policy_or_mechanism VARCHAR(255),
  evidence_category VARCHAR(80),
  likely_public_actor VARCHAR(255),
  funding_or_procurement_mode VARCHAR(255),
  what_it_supports TEXT,
  relevance_level VARCHAR(32),
  interpretation_boundary TEXT,
  source_id VARCHAR(128)
);

-- V4: 社区生命故事案例
CREATE TABLE IF NOT EXISTS community_life_story_cases (
  community_case_id VARCHAR(32) PRIMARY KEY,
  project_name VARCHAR(255),
  location VARCHAR(128),
  delivery_model VARCHAR(255),
  year INT,
  elderly_participants DECIMAL(12,2),
  activity_count DECIMAL(12,2),
  volunteer_person_times DECIMAL(12,2),
  volunteer_hours DECIMAL(12,2),
  output_type VARCHAR(255),
  funding_model VARCHAR(255),
  community_value TEXT,
  evidence_level VARCHAR(8),
  verification_status VARCHAR(64),
  source_id VARCHAR(128),
  notes TEXT
);

-- V4: To G 产品路线图（分析推断，不是政策事实）
CREATE TABLE IF NOT EXISTS tog_opportunity_map (
  route_id VARCHAR(32) PRIMARY KEY,
  route VARCHAR(80),
  entry_scene VARCHAR(255),
  likely_counterparty VARCHAR(255),
  possible_budget_path VARCHAR(255),
  evidence_basis TEXT,
  priority VARCHAR(32),
  recommended_next_step TEXT,
  claim_type VARCHAR(32),
  boundary TEXT
);
