#if canImport(SwiftUI)
import SwiftUI
import HealthEngine

/// 手机端：环境与生活数据融合校正页（日光时长、环境噪音、温湿度心率校正）
public struct PhoneEnvironmentView: View {
    public let daylightMinutes: Double
    public let ambientNoiseDb: Double
    public let ambientTempC: Double

    public init(daylightMinutes: Double, ambientNoiseDb: Double, ambientTempC: Double) {
        self.daylightMinutes = daylightMinutes
        self.ambientNoiseDb = ambientNoiseDb
        self.ambientTempC = ambientTempC
    }

    public var body: some View {
        NavigationStack {
            List {
                Section("户外日光照射") {
                    LabeledContent("今日累计日照", value: "\(Int(daylightMinutes.rounded())) 分钟")
                    Text(daylightMinutes >= 30
                         ? "日照时长已达标，有助于稳定昼夜节律与夜间褪黑素分泌。"
                         : "今日户外日照偏少，建议午后到户外散步 15 分钟以改善夜间入睡质量。")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                Section("环境音量暴露") {
                    LabeledContent("日间平均音量", value: "\(Int(ambientNoiseDb.rounded())) 分贝")
                    Text(ambientNoiseDb >= 75
                         ? "环境噪音偏高，会隐性抬高交感神经压力，建议佩戴降噪耳机并适当远离嘈杂环境。"
                         : "今日环境音量处于舒适区间，未产生额外神经疲劳压力。")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                Section("温湿度心率漂移校正") {
                    LabeledContent("当前环境温度", value: String(format: "%.1f ℃", ambientTempC))
                    Text(ambientTempC > 26
                         ? "高温环境会导致运动心率自然偏高，算法已自动折减训练负荷，避免误判为体能透支。"
                         : "当前环境温度适宜，运动心率无需额外高温折减校正。")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("环境")
        }
    }
}
#endif
