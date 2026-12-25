# 苹果手表健康分析与行动建议应用

只读抓取系统健康数据，提供 14 天个人基线分析、双端实时展示与可执行行动建议。

## 目录结构

- `docs/产品设计方案.md`：产品定位、核心评分与负荷算法、数据读取清单与全机型兼容降级策略
- `prototypes/`：手表端与手机端可交互原型
- `Sources/HealthEngine/`：纯核心算法引擎（恢复度评分、运动负荷与高温校正、睡眠债务与多指标异常预警、综合行动建议）
- `Sources/HealthKitAdapter/`：系统健康数据只读抓取适配层
- `Sources/WatchApp/`：手表端原生界面骨架
- `Sources/iOSApp/`：手机端原生界面骨架（自动跟随系统浅色/深色外观）
- `Tests/HealthEngineTests/`：核心算法单元测试（含青春版无腕温血氧优雅降级用例）
- `.github/workflows/ci-macos.yml`：云端苹果构建机自动测试工作流
