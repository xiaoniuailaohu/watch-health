# 苹果手表健康分析与行动建议应用

只读抓取系统健康数据，提供 14 天个人基线分析、双端实时展示与可执行行动建议。

## 目录结构

- `docs/产品设计方案.md`：产品定位、核心评分与负荷算法、数据读取清单与全机型兼容降级策略
- `prototypes/`：手表端与手机端可交互原型（可直接用浏览器打开体验）
- `Sources/HealthEngine/`：纯核心算法引擎（恢复度评分、运动负荷与高温校正、睡眠债务与多指标异常预警、习惯影响量化、长期趋势关联、综合行动建议）
- `Sources/HealthKitAdapter/`：系统健康数据只读抓取适配层
- `Sources/WatchApp/`：手表端原生界面与表盘小组件
- `Sources/iOSApp/`：手机端原生界面（自动跟随系统浅色/深色外观）
- `AppEntry/` & `Entitlements/` & `project.yml`：一键生成双端苹果工程的入口与权限配置
- `Tests/HealthEngineTests/`：核心算法单元测试
- `.github/workflows/ci-macos.yml`：云端苹果构建机自动测试工作流

## 后续在苹果电脑上一键启动步骤

```bash
# 1. 拉取仓库
git clone https://github.com/xiaoniuailaohu/watch-health.git
cd watch-health

# 2. 安装工程生成工具并一键生成双端工程
brew install xcodegen
xcodegen generate

# 3. 直接用苹果官方开发工具打开运行模拟器或真机
open WatchHealth.xcodeproj
```
