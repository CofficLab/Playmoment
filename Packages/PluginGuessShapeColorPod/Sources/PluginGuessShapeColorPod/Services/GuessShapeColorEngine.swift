import Foundation

enum GuessShapeColorEngine {
    static let items: [GuessItem] = [
        GuessItem(id: "apple", name: "苹果", icon: "apple.logo", category: "水果", colorName: "红色", shapeName: "圆圆的", useHint: "能吃，甜甜脆脆", keywords: ["红色", "圆圆的", "能吃", "水果", "会长在树上"], focus: [.observation, .association], bodyHex: "D94A3D", accentHex: "7AA95C"),
        GuessItem(id: "banana", name: "香蕉", icon: "moon.fill", category: "水果", colorName: "黄色", shapeName: "弯弯的", useHint: "能剥皮吃", keywords: ["黄色", "弯弯的", "能吃", "水果", "像月牙"], focus: [.observation, .association], bodyHex: "F2C84B", accentHex: "8A6A20"),
        GuessItem(id: "orange", name: "橘子", icon: "circle.fill", category: "水果", colorName: "橙色", shapeName: "圆圆的", useHint: "一瓣一瓣的", keywords: ["橙色", "圆圆的", "能吃", "水果", "有很多瓣"], focus: [.observation, .language], bodyHex: "F28C28", accentHex: "7E4B18"),
        GuessItem(id: "watermelon", name: "西瓜", icon: "circle.fill", category: "水果", colorName: "绿色", shapeName: "大大的圆形", useHint: "夏天常吃，里面是红色", keywords: ["绿色", "大大的", "圆圆的", "能吃", "夏天"], focus: [.observation, .association], bodyHex: "4D9F57", accentHex: "D64B55"),
        GuessItem(id: "strawberry", name: "草莓", icon: "heart.fill", category: "水果", colorName: "红色", shapeName: "像小爱心", useHint: "有很多小点点", keywords: ["红色", "小小的", "能吃", "水果", "有点点"], focus: [.observation, .language], bodyHex: "D83A4A", accentHex: "F7D26A"),
        GuessItem(id: "sun", name: "太阳", icon: "sun.max.fill", category: "自然", colorName: "黄色", shapeName: "圆圆的", useHint: "会发光，很温暖", keywords: ["黄色", "圆圆的", "会发光", "在天上", "白天出现"], focus: [.association, .language], bodyHex: "F5B83D", accentHex: "C86B2D"),
        GuessItem(id: "moon", name: "月亮", icon: "moon.fill", category: "自然", colorName: "白色", shapeName: "弯弯或圆圆", useHint: "晚上常看到", keywords: ["白色", "弯弯的", "在天上", "晚上出现", "会变化"], focus: [.observation, .association], bodyHex: "E7E2C8", accentHex: "6C7590"),
        GuessItem(id: "star", name: "星星", icon: "star.fill", category: "自然", colorName: "亮亮的", shapeName: "尖尖的", useHint: "晚上在天上闪", keywords: ["亮亮的", "尖尖的", "在天上", "晚上出现", "会闪"], focus: [.observation, .language], bodyHex: "F6D65B", accentHex: "4A5B86"),
        GuessItem(id: "ball", name: "球", icon: "circle.fill", category: "玩具", colorName: "很多颜色", shapeName: "圆圆的", useHint: "可以滚，可以拍", keywords: ["圆圆的", "能滚动", "能玩", "可以拍", "玩具"], focus: [.observation, .association], bodyHex: "3E7BD8", accentHex: "F2A33B"),
        GuessItem(id: "block", name: "积木", icon: "cube.fill", category: "玩具", colorName: "很多颜色", shapeName: "方方的", useHint: "可以搭高高", keywords: ["方方的", "很多颜色", "能搭起来", "玩具", "一块一块"], focus: [.observation, .language], bodyHex: "DD5B43", accentHex: "3E8E6C"),
        GuessItem(id: "car", name: "小汽车", icon: "car.fill", category: "交通", colorName: "很多颜色", shapeName: "长长的", useHint: "有轮子，会开", keywords: ["有轮子", "会跑", "交通工具", "能坐人", "路上见到"], focus: [.association, .language], bodyHex: "D94A3D", accentHex: "2D3748"),
        GuessItem(id: "bus", name: "公交车", icon: "bus.fill", category: "交通", colorName: "常见黄色或绿色", shapeName: "长方形", useHint: "很多人一起坐", keywords: ["大大的", "长方形", "有轮子", "很多座位", "交通工具"], focus: [.observation, .association], bodyHex: "E6B845", accentHex: "355C7D"),
        GuessItem(id: "train", name: "火车", icon: "tram.fill", category: "交通", colorName: "很多颜色", shapeName: "长长的", useHint: "一节一节在轨道上跑", keywords: ["长长的", "一节一节", "在轨道上", "交通工具", "会发出声音"], focus: [.association, .language], bodyHex: "4A7EBB", accentHex: "2E2E2E"),
        GuessItem(id: "cup", name: "杯子", icon: "cup.and.saucer.fill", category: "生活", colorName: "很多颜色", shapeName: "圆口的", useHint: "用来喝水", keywords: ["能装水", "有圆圆的口", "生活用品", "可以拿着", "喝水用"], focus: [.observation, .association], bodyHex: "5AA7A7", accentHex: "F2E8D5"),
        GuessItem(id: "bowl", name: "碗", icon: "circle.bottomhalf.filled", category: "生活", colorName: "很多颜色", shapeName: "圆圆的", useHint: "吃饭会用", keywords: ["圆圆的", "能装饭", "吃饭用", "生活用品", "放在桌上"], focus: [.association, .language], bodyHex: "E9E1D0", accentHex: "7196A6"),
        GuessItem(id: "spoon", name: "勺子", icon: "oval.fill", category: "生活", colorName: "银色", shapeName: "一头圆一头长", useHint: "喝汤会用", keywords: ["银色", "长长的", "一头圆", "吃饭用", "能舀汤"], focus: [.observation, .language], bodyHex: "C7CDD5", accentHex: "677184"),
        GuessItem(id: "book", name: "书", icon: "book.closed.fill", category: "学习", colorName: "很多颜色", shapeName: "方方的", useHint: "可以翻页，可以看故事", keywords: ["方方的", "能翻页", "有图画", "能读", "学习用品"], focus: [.language, .association], bodyHex: "7B5DD6", accentHex: "F2D66B"),
        GuessItem(id: "pencil", name: "铅笔", icon: "pencil", category: "学习", colorName: "黄色或木色", shapeName: "细细长长", useHint: "可以写字画画", keywords: ["细细的", "长长的", "能写字", "能画画", "学习用品"], focus: [.observation, .language], bodyHex: "E5B94C", accentHex: "3D3D3D"),
        GuessItem(id: "bag", name: "书包", icon: "backpack.fill", category: "学习", colorName: "很多颜色", shapeName: "方方鼓鼓", useHint: "上学背在身上", keywords: ["能背", "能装书", "上学用", "有带子", "生活用品"], focus: [.association, .language], bodyHex: "5C7CFA", accentHex: "263C7A"),
        GuessItem(id: "umbrella", name: "雨伞", icon: "umbrella.fill", category: "生活", colorName: "很多颜色", shapeName: "打开像半圆", useHint: "下雨时挡雨", keywords: ["能打开", "挡雨", "有把手", "下雨用", "像小屋顶"], focus: [.association, .language], bodyHex: "D75F8F", accentHex: "52489C"),
        GuessItem(id: "shoe", name: "鞋子", icon: "shoe.fill", category: "穿戴", colorName: "很多颜色", shapeName: "长长的", useHint: "穿在脚上", keywords: ["穿在脚上", "一双两个", "走路用", "生活用品", "有鞋底"], focus: [.association, .language], bodyHex: "6B4F3F", accentHex: "D6B089"),
        GuessItem(id: "hat", name: "帽子", icon: "party.popper.fill", category: "穿戴", colorName: "很多颜色", shapeName: "圆顶的", useHint: "戴在头上", keywords: ["戴在头上", "能遮太阳", "穿戴用品", "有帽檐", "圆圆的顶"], focus: [.observation, .association], bodyHex: "E86F51", accentHex: "F2D2A2"),
        GuessItem(id: "clock", name: "钟表", icon: "clock.fill", category: "生活", colorName: "很多颜色", shapeName: "圆圆的", useHint: "可以看时间", keywords: ["圆圆的", "有指针", "会走动", "看时间", "挂在墙上"], focus: [.observation, .association], bodyHex: "F2F0E6", accentHex: "2E4A62"),
        GuessItem(id: "house", name: "房子", icon: "house.fill", category: "建筑", colorName: "很多颜色", shapeName: "有三角屋顶", useHint: "人住在里面", keywords: ["有门", "有窗", "能住人", "有屋顶", "建筑"], focus: [.association, .language], bodyHex: "D96C4A", accentHex: "7A9E7E"),
        GuessItem(id: "tree", name: "大树", icon: "tree.fill", category: "自然", colorName: "绿色和棕色", shapeName: "高高的", useHint: "有树叶和树干", keywords: ["绿色", "高高的", "有叶子", "有树干", "在户外"], focus: [.observation, .language], bodyHex: "4C9A55", accentHex: "7B4F2A"),
        GuessItem(id: "flower", name: "花", icon: "camera.macro", category: "自然", colorName: "很多颜色", shapeName: "一瓣一瓣", useHint: "闻起来香香的", keywords: ["很多颜色", "有花瓣", "会开", "香香的", "在花园"], focus: [.observation, .language], bodyHex: "E25C91", accentHex: "5CA96B"),
        GuessItem(id: "fish", name: "鱼", icon: "fish.fill", category: "动物", colorName: "很多颜色", shapeName: "扁扁长长", useHint: "在水里游", keywords: ["在水里", "会游泳", "有尾巴", "动物", "扁扁的"], focus: [.association, .language], bodyHex: "4DA6D9", accentHex: "F0C66E"),
        GuessItem(id: "rabbit", name: "兔子", icon: "hare.fill", category: "动物", colorName: "白色或灰色", shapeName: "耳朵长长", useHint: "爱蹦蹦跳跳", keywords: ["长耳朵", "会跳", "动物", "爱吃胡萝卜", "毛茸茸"], focus: [.observation, .association], bodyHex: "E8E2D9", accentHex: "D0849C"),
        GuessItem(id: "cat", name: "小猫", icon: "cat.fill", category: "动物", colorName: "很多颜色", shapeName: "小小的", useHint: "会喵喵叫", keywords: ["会喵喵叫", "有胡须", "有尾巴", "动物", "会抓"], focus: [.observation, .language], bodyHex: "8A7A68", accentHex: "F0C36D"),
        GuessItem(id: "dog", name: "小狗", icon: "dog.fill", category: "动物", colorName: "很多颜色", shapeName: "四条腿", useHint: "会汪汪叫", keywords: ["会汪汪叫", "有尾巴", "四条腿", "动物", "会看家"], focus: [.association, .language], bodyHex: "A96F43", accentHex: "4B3B32")
    ]

    static func nextItem(excluding recentIDs: [String]) -> GuessItem {
        let candidates = items.filter { !recentIDs.contains($0.id) }
        return (candidates.isEmpty ? items : candidates).randomElement() ?? items[0]
    }
}
