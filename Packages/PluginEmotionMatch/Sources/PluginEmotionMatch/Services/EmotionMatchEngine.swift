import Foundation

enum EmotionMatchEngine {
    static let scenarios: [ScenarioCard] = [
        ScenarioCard(id: "gift", emotion: .happy, title: "收到礼物", detail: "打开盒子，里面是喜欢的玩具。", icon: "gift.fill"),
        ScenarioCard(id: "friend-play", emotion: .happy, title: "朋友一起玩", detail: "和好朋友轮流搭积木。", icon: "person.2.fill"),
        ScenarioCard(id: "toy-broken", emotion: .sad, title: "玩具坏了", detail: "最喜欢的小车轮子掉了。", icon: "wrench.and.screwdriver.fill"),
        ScenarioCard(id: "rain-cancel", emotion: .sad, title: "下雨不能出门", detail: "本来想去公园，现在要等一等。", icon: "cloud.rain.fill"),
        ScenarioCard(id: "grabbed-toy", emotion: .angry, title: "玩具被抢走", detail: "还没玩完，别人突然拿走。", icon: "hand.raised.fill"),
        ScenarioCard(id: "queue-cut", emotion: .angry, title: "排队被插队", detail: "认真排队时，有人站到前面。", icon: "figure.stand.line.dotted.figure.stand"),
        ScenarioCard(id: "loud-sound", emotion: .surprised, title: "听到大声音", detail: "砰的一声，大家都看过去。", icon: "speaker.wave.3.fill"),
        ScenarioCard(id: "magic", emotion: .surprised, title: "看到魔术", detail: "空空的帽子里变出花。", icon: "wand.and.stars"),
        ScenarioCard(id: "dark-room", emotion: .scared, title: "房间很黑", detail: "灯还没打开，看不清周围。", icon: "lightbulb.slash.fill"),
        ScenarioCard(id: "lost-parent", emotion: .scared, title: "一时找不到家长", detail: "在商店里转身没看到熟悉的人。", icon: "questionmark.circle.fill"),
        ScenarioCard(id: "bedtime", emotion: .sleepy, title: "到了睡觉时间", detail: "眼睛慢慢闭上，想抱着小枕头。", icon: "bed.double.fill"),
        ScenarioCard(id: "long-trip", emotion: .sleepy, title: "坐车很久", detail: "车轻轻晃，身体想休息。", icon: "car.fill"),
        ScenarioCard(id: "draw-good", emotion: .proud, title: "画得很好", detail: "认真画完一幅画，大家看见了。", icon: "paintbrush.pointed.fill"),
        ScenarioCard(id: "help-clean", emotion: .proud, title: "帮忙收拾", detail: "把玩具放回盒子，房间变整齐。", icon: "shippingbox.fill"),
        ScenarioCard(id: "deep-breath", emotion: .calm, title: "深呼吸", detail: "慢慢吸气，慢慢呼气，心里安静下来。", icon: "wind"),
        ScenarioCard(id: "reading", emotion: .calm, title: "安静看书", detail: "坐在垫子上听故事。", icon: "book.closed.fill")
    ]

    static func makeRound(pairCount: Int = 5) -> EmotionRound {
        let selected = Array(scenarios.shuffled().prefix(pairCount))
        let emotions = selected.map { EmotionCard(id: "emotion-\($0.id)", emotion: $0.emotion) }.shuffled()
        return EmotionRound(id: UUID(), scenarios: selected.shuffled(), emotions: emotions)
    }
}
