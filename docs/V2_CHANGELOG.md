# V1 → V2 口径修正记录

| 问题 | V1 | V2 |
|---|---|---|
| 已核验来源 | USER_PROVIDED_EXACT_URL也可进核心 | 只允许真正VERIFIED状态 |
| AI字段 | 0/1，未披露常被写0 | YES/NO/UNKNOWN |
| 服务人数 | elderly_served单列 | 独立people表 + service_stage |
| 产出 | books/video混在项目表 | 独立outputs表 + output_type |
| 周期 | 所有天数看起来同口径 | duration_basis + comparability |
| 浙江城市分母 | 易误写每万老人床位 | 明确只有全体常住人口 |
| 时间序列 | LAG直接算所有年份 | 加可比性标记，断点不算严格同比 |
| <3% | 存3，靠notes解释 | comparison_operator + upper_bound |
| 护理员指标 | 只存24.65 | 报告值24.65 + 派生25.05 + scope check |
