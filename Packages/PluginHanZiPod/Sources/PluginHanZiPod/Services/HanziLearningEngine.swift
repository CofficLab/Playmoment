import AVFoundation
import Foundation

@MainActor
protocol HanziSpeechService {
    func speak(_ text: String)
    func stop()
}

@MainActor
final class SystemHanziSpeechService: NSObject, HanziSpeechService {
    private let synthesizer = AVSpeechSynthesizer()

    isolated deinit {
        synthesizer.stopSpeaking(at: .immediate)
    }

    func speak(_ text: String) {
        synthesizer.stopSpeaking(at: .immediate)
        #if os(iOS)
        try? AVAudioSession.sharedInstance().setCategory(.playback, options: [.duckOthers])
        try? AVAudioSession.sharedInstance().setActive(true)
        #endif
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: "zh-CN")
        utterance.rate = 0.38
        utterance.pitchMultiplier = 1.08
        synthesizer.speak(utterance)
    }

    func stop() {
        synthesizer.stopSpeaking(at: .immediate)
    }
}

enum HanziLibrary {
    static let characters: [HanziCharacter] = [
        make("日", "ri", 4, "太阳，也表示一天", "像圆圆的太阳，中间有一道光", "sun.max.fill", "F4B942", ["日光": "太阳的光", "生日": "出生的日子", "日子": "一天一天的时间"], "今天有太阳，日光暖暖的。", 4, 1),
        make("月", "yue", 4, "月亮，也表示月份", "像弯弯的月亮挂在天上", "moon.stars.fill", "7D8CC4", ["月亮": "夜晚天上的亮光", "月牙": "弯弯的月亮", "一月": "一年开始的月份"], "月亮出来了，星星也来了。", 4, 1),
        make("山", "shan", 1, "高高的山峰", "像三座山峰连在一起", "mountain.2.fill", "50A878", ["大山": "高高的山", "山上": "山的上面", "山羊": "会爬山的羊"], "小羊慢慢走到山上。", 3, 1),
        make("水", "shui", 3, "能喝、会流动的水", "像水流弯弯地向前跑", "drop.fill", "5B8DEF", ["水杯": "装水的杯子", "河水": "河里的水", "喝水": "把水喝下去"], "口渴了，我们一起喝水。", 4, 1),
        make("火", "huo", 3, "会发光发热的火", "像小火苗跳起来", "flame.fill", "E45858", ["火苗": "小小的火", "火车": "长长的车", "灯火": "亮亮的光"], "火苗很热，要离远一点。", 4, 1),
        make("木", "mu", 4, "树木、木头", "像一棵树站在地上", "tree.fill", "8E6A45", ["木头": "树变成的材料", "木门": "木头做的门", "树木": "一棵棵树"], "公园里有很多树木。", 4, 1),
        make("口", "kou", 3, "嘴巴，也像一个开口", "像张开的嘴巴", "mouth.fill", "E59E32", ["开口": "张开嘴说话", "门口": "门的地方", "口袋": "衣服上能装东西的袋子"], "宝宝张开口，说你好。", 3, 1),
        make("手", "shou", 3, "我们的手", "像手指轻轻伸开", "hand.raised.fill", "D98B5F", ["小手": "小朋友的手", "拍手": "两只手拍一拍", "洗手": "把手洗干净"], "吃饭前要洗手。", 4, 1),
        make("人", "ren", 2, "一个人、大家", "像一个人站着走路", "figure.stand", "6D7893", ["大人": "长大的成年人", "人们": "许多人", "家人": "家里的亲人"], "家人一起听故事。", 2, 1),
        make("大", "da", 4, "很大、长大", "像人张开手臂说很大", "arrow.up.left.and.arrow.down.right", "9B6BDF", ["大山": "很高的山", "大门": "很大的门", "长大": "慢慢变大"], "我长大了，会自己收玩具。", 3, 1),
        make("小", "xiao", 3, "很小、小朋友", "中间一竖，两边点点小小的", "circle.grid.cross.fill", "4AA3A2", ["小猫": "小小的猫", "小手": "小朋友的手", "大小": "大和小"], "小猫在窗边晒太阳。", 3, 1),
        make("上", "shang", 4, "上面、向上", "一条线在上方", "arrow.up.circle.fill", "5B8DEF", ["上山": "走到山上", "上面": "在高处", "早上": "一天开始的时候"], "早上，太阳升上来。", 3, 1),
        make("下", "xia", 4, "下面、向下", "一点在下面", "arrow.down.circle.fill", "50A878", ["下雨": "雨落下来", "下面": "在低处", "下午": "中午之后"], "下雨了，我们撑伞。", 3, 1),
        make("田", "tian", 2, "种庄稼的田地", "像分成四块的小田地", "square.grid.2x2.fill", "A6A044", ["田地": "种东西的地方", "水田": "有水的田", "田里": "田的里面"], "田里长出了绿绿的苗。", 5, 2),
        make("禾", "he", 2, "谷子、庄稼", "像一株低头的禾苗", "leaf.fill", "88A650", ["禾苗": "小小的庄稼", "禾田": "长禾苗的田", "禾木": "禾和木"], "禾苗在风里轻轻摇。", 5, 2),
        make("米", "mi", 3, "米饭的米", "像米粒向四周散开", "sparkles", "EBCB63", ["米饭": "用米做的饭", "大米": "一粒粒米", "米粒": "小小的米"], "碗里有香香的米饭。", 6, 2),
        make("天", "tian", 1, "天空、天气", "大字上面多一横，像头顶的天空", "cloud.sun.fill", "4F9DD9", ["天空": "头顶上蓝蓝的地方", "天气": "晴天雨天", "今天": "这一天"], "今天的天空很蓝。", 4, 2),
        make("云", "yun", 2, "天上的云", "像云朵飘来飘去", "cloud.fill", "89A9C9", ["白云": "白白的云", "云朵": "一朵云", "云上": "云的上面"], "白云像棉花一样软。", 4, 2),
        make("雨", "yu", 3, "从云里落下来的水", "像雨点从云里落下来", "cloud.rain.fill", "6388B8", ["下雨": "雨落下来", "雨伞": "挡雨的伞", "雨点": "一滴滴雨"], "下雨了，雨点敲窗户。", 8, 2),
        make("花", "hua", 1, "漂亮的花", "草字头下面开出花", "camera.macro", "E56B9F", ["花朵": "一朵花", "红花": "红色的花", "花园": "有很多花的地方"], "花园里开了红花。", 7, 2)
    ]

    static func dailyCharacters(limit: Int = 5, stats: HanziLearningStats) -> [HanziCharacter] {
        characters
            .sorted { lhs, rhs in
                let left = stats.progress[lhs.id]?.mastery ?? 0
                let right = stats.progress[rhs.id]?.mastery ?? 0
                if left == right { return lhs.difficulty < rhs.difficulty }
                return left < right
            }
            .prefix(limit)
            .map { $0 }
    }

    static func makeQuiz(for target: HanziCharacter) -> HanziQuiz {
        let distractors = characters
            .filter { $0.id != target.id }
            .shuffled()
            .prefix(3)
            .map { HanziQuizOption(id: $0.id, character: $0.character) }
        let options = (distractors + [HanziQuizOption(id: target.id, character: target.character)]).shuffled()
        return HanziQuiz(
            id: UUID(),
            prompt: "请找到：\(target.pinyinWithTone)  \(target.meaning)",
            targetID: target.id,
            options: options
        )
    }

    private static func make(
        _ character: String,
        _ pinyin: String,
        _ tone: Int,
        _ meaning: String,
        _ visualHint: String,
        _ imageSymbol: String,
        _ color: String,
        _ words: [String: String],
        _ sentence: String,
        _ strokeCount: Int,
        _ difficulty: Int
    ) -> HanziCharacter {
        HanziCharacter(
            id: character,
            character: character,
            pinyin: pinyin,
            tone: tone,
            meaning: meaning,
            visualHint: visualHint,
            imageSymbol: imageSymbol,
            themeColorHex: color,
            words: words.map { WordExample(id: UUID(), text: $0.key, hint: $0.value) }.sorted { $0.text < $1.text },
            sentence: sentence,
            strokeCount: strokeCount,
            difficulty: difficulty
        )
    }
}

extension HanziCharacter {
    var pinyinWithTone: String {
        "\(pinyin)\(tone)"
    }

    var spokenLesson: String {
        "\(character)，\(pinyinWithTone)。\(meaning)。\(visualHint)。"
    }
}
