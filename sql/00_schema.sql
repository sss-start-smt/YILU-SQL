PRAGMA foreign_keys = ON;

CREATE TABLE sources (
  source_id TEXT PRIMARY KEY,
  title TEXT NOT NULL,
  publisher TEXT,
  source_type TEXT,
  publication_date TEXT,
  source_url TEXT,
  evidence_level TEXT CHECK(evidence_level IN ('A','B','C','D')),
  verification_status TEXT,
  notes TEXT
);

CREATE VIEW v_core_sources AS
SELECT *
FROM sources
WHERE evidence_level IN ('A','B')
  AND verification_status IN (
    'VERIFIED_PRIMARY',
    'VERIFIED_OFFICIAL_REPRINT',
    'VERIFIED_MIRROR',
    'VERIFIED_SECONDARY'
  );

CREATE TABLE national_aging_population (
  year INTEGER PRIMARY KEY,
  population_60_plus_10k REAL NOT NULL,
  share_60_plus_pct REAL NOT NULL,
  population_65_plus_10k REAL NOT NULL,
  share_65_plus_pct REAL NOT NULL,
  statistical_time_basis TEXT,
  source_id TEXT,
  scope_note TEXT,
  comparable_with_previous_year INTEGER,
  comparability_note TEXT,
  FOREIGN KEY(source_id) REFERENCES sources(source_id)
);

CREATE TABLE national_eldercare_supply (
  year INTEGER PRIMARY KEY,
  facilities_10k REAL,
  total_beds_10k REAL,
  registered_institutions_10k REAL,
  institution_beds_10k REAL,
  community_facilities_10k REAL,
  community_beds_10k REAL,
  nursing_bed_share_pct REAL,
  institution_year_end_service_people_10k REAL,
  source_id TEXT,
  scope_note TEXT,
  comparable_with_previous_year INTEGER,
  comparability_note TEXT,
  FOREIGN KEY(source_id) REFERENCES sources(source_id)
);

CREATE TABLE zhejiang_eldercare_2024 (
  year INTEGER PRIMARY KEY,
  registered_60_plus_10k REAL,
  registered_60_plus_share_pct REAL,
  registered_65_plus_10k REAL,
  registered_65_plus_share_pct REAL,
  resident_60_plus_10k REAL,
  resident_60_plus_share_pct REAL,
  resident_65_plus_10k REAL,
  resident_65_plus_share_pct REAL,
  registered_institutions INTEGER,
  institution_beds_10k REAL,
  private_institutions INTEGER,
  private_beds_10k REAL,
  nursing_beds_10k REAL,
  nursing_bed_share_pct REAL,
  dementia_care_beds_10k REAL,
  certified_caregivers_10k REAL,
  medical_nursing_integration_institutions INTEGER,
  meal_delivery_points_10k REAL,
  dependency_ratio_60_plus_pct REAL,
  dependency_ratio_65_plus_pct REAL,
  source_ids TEXT,
  verification_status TEXT,
  notes TEXT,
  caregivers_per_10k_elderly_reported REAL,
  caregivers_per_10k_elderly_derived REAL,
  caregiver_rate_consistency_flag TEXT,
  caregiver_rate_scope_note TEXT
);

CREATE TABLE zhejiang_city_resources_2025_to_verify (
  city TEXT PRIMARY KEY,
  year INTEGER,
  institutions INTEGER,
  beds_10k REAL,
  private_institutions INTEGER,
  private_beds_10k REAL,
  private_institution_share_pct REAL,
  private_bed_share_pct REAL,
  beds_per_institution REAL,
  source_id TEXT,
  evidence_level TEXT,
  verification_status TEXT,
  notes TEXT,
  analysis_scope TEXT,
  elderly_denominator_available INTEGER,
  metric_use_note TEXT
);

CREATE TABLE zhejiang_city_population_2024 (
  city TEXT PRIMARY KEY,
  year INTEGER,
  resident_population_10k REAL,
  source_id TEXT,
  evidence_level TEXT,
  verification_status TEXT,
  notes TEXT,
  population_type TEXT,
  elderly_population_available INTEGER,
  metric_use_note TEXT
);

CREATE TABLE memory_projects (
  project_id TEXT PRIMARY KEY,
  project_name TEXT NOT NULL,
  city TEXT,
  province TEXT,
  start_year INTEGER,
  organization_type TEXT,
  interviews REAL,
  duration_min_days REAL,
  duration_max_days REAL,
  duration_basis TEXT,
  duration_comparability TEXT,
  ai_usage_status TEXT CHECK(ai_usage_status IN ('YES','NO','UNKNOWN')),
  human_involvement_status TEXT CHECK(human_involvement_status IN ('YES','NO','UNKNOWN')),
  interview_sessions_per_elder REAL,
  source_id TEXT,
  evidence_level TEXT,
  verification_status TEXT,
  notes TEXT,
  FOREIGN KEY(source_id) REFERENCES sources(source_id)
);

CREATE TABLE memory_project_people (
  people_metric_id TEXT PRIMARY KEY,
  project_id TEXT NOT NULL,
  people_count REAL NOT NULL,
  service_stage TEXT NOT NULL,
  count_basis TEXT,
  source_id TEXT,
  notes TEXT,
  FOREIGN KEY(project_id) REFERENCES memory_projects(project_id),
  FOREIGN KEY(source_id) REFERENCES sources(source_id)
);

CREATE TABLE memory_project_outputs (
  output_metric_id TEXT PRIMARY KEY,
  project_id TEXT NOT NULL,
  output_type TEXT NOT NULL,
  output_count REAL NOT NULL,
  unit TEXT,
  source_id TEXT,
  notes TEXT,
  FOREIGN KEY(project_id) REFERENCES memory_projects(project_id),
  FOREIGN KEY(source_id) REFERENCES sources(source_id)
);

CREATE TABLE market_evidence (
  metric_id TEXT PRIMARY KEY,
  metric TEXT NOT NULL,
  value_numeric REAL,
  unit TEXT,
  year INTEGER,
  geography TEXT,
  evidence_type TEXT,
  evidence_level TEXT,
  verification_status TEXT,
  source_id TEXT,
  notes TEXT,
  comparison_operator TEXT,
  value_type TEXT,
  FOREIGN KEY(source_id) REFERENCES sources(source_id)
);

CREATE TABLE psychological_need_evidence (
  evidence_id TEXT PRIMARY KEY,
  metric TEXT,
  value_numeric REAL,
  unit TEXT,
  report_year INTEGER,
  scope TEXT,
  institution_count INTEGER,
  resident_count INTEGER,
  evidence_role TEXT,
  evidence_level TEXT,
  verification_status TEXT,
  source_id TEXT,
  interpretation_boundary TEXT,
  FOREIGN KEY(source_id) REFERENCES sources(source_id)
);

CREATE TABLE policy_funding_evidence (
  year INTEGER PRIMARY KEY,
  elderly_welfare_funds_100m REAL,
  eldercare_service_funds_100m REAL,
  unit TEXT,
  evidence_level TEXT,
  verification_status TEXT,
  source_id TEXT,
  evidence_role TEXT,
  interpretation_boundary TEXT,
  FOREIGN KEY(source_id) REFERENCES sources(source_id)
);

CREATE TABLE community_service_network (
  community_metric_id TEXT PRIMARY KEY,
  geography TEXT,
  admin_level TEXT,
  year INTEGER,
  metric TEXT,
  value_numeric REAL,
  unit TEXT,
  service_layer TEXT,
  evidence_role TEXT,
  source_id TEXT,
  notes TEXT,
  FOREIGN KEY(source_id) REFERENCES sources(source_id)
);

CREATE TABLE tog_policy_procurement_evidence (
  evidence_id TEXT PRIMARY KEY,
  geography TEXT,
  year INTEGER,
  policy_or_mechanism TEXT,
  evidence_category TEXT,
  likely_public_actor TEXT,
  funding_or_procurement_mode TEXT,
  what_it_supports TEXT,
  relevance_level TEXT,
  interpretation_boundary TEXT,
  source_id TEXT,
  FOREIGN KEY(source_id) REFERENCES sources(source_id)
);

CREATE TABLE community_life_story_cases (
  community_case_id TEXT PRIMARY KEY,
  project_name TEXT,
  location TEXT,
  delivery_model TEXT,
  year INTEGER,
  elderly_participants REAL,
  activity_count REAL,
  volunteer_person_times REAL,
  volunteer_hours REAL,
  output_type TEXT,
  funding_model TEXT,
  community_value TEXT,
  evidence_level TEXT,
  verification_status TEXT,
  source_id TEXT,
  notes TEXT,
  FOREIGN KEY(source_id) REFERENCES sources(source_id)
);

CREATE TABLE tog_opportunity_map (
  route_id TEXT PRIMARY KEY,
  route TEXT,
  entry_scene TEXT,
  likely_counterparty TEXT,
  possible_budget_path TEXT,
  evidence_basis TEXT,
  priority TEXT,
  recommended_next_step TEXT,
  claim_type TEXT,
  boundary TEXT
);

CREATE TABLE unverified_context_backlog (
  item_id TEXT PRIMARY KEY,
  metric TEXT,
  value_numeric REAL,
  unit TEXT,
  geography TEXT,
  source_description TEXT,
  verification_status TEXT,
  notes TEXT
);

CREATE VIEW v_psychological_need_core AS
SELECT * FROM psychological_need_evidence
WHERE evidence_level IN ('A','B') AND verification_status LIKE 'VERIFIED%';

CREATE VIEW v_policy_funding_core AS
SELECT * FROM policy_funding_evidence
WHERE evidence_level IN ('A','B') AND verification_status LIKE 'VERIFIED%';

CREATE VIEW v_community_network_core AS
SELECT c.*
FROM community_service_network c
JOIN v_core_sources s ON c.source_id=s.source_id;

CREATE VIEW v_tog_policy_core AS
SELECT t.*
FROM tog_policy_procurement_evidence t
JOIN v_core_sources s ON t.source_id=s.source_id
WHERE t.relevance_level IN ('HIGH','MEDIUM_HIGH','MEDIUM');

CREATE VIEW v_community_life_story_core AS
SELECT c.*
FROM community_life_story_cases c
JOIN v_core_sources s ON c.source_id=s.source_id
WHERE c.evidence_level IN ('A','B') AND c.verification_status LIKE 'VERIFIED%';

CREATE VIEW v_product_core_sources AS
SELECT * FROM v_core_sources;
