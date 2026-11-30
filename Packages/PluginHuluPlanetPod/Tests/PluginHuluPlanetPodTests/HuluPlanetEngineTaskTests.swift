import Foundation
import Testing

@testable import PluginHuluPlanetPod

/// 日期键：日常按天、每周按周
@Suite("HuluPlanetEngine / 日期键")
struct HuluPlanetEngineDateKeyTests {
    /// 固定为 UTC 时区，避免用例受运行机器时区影响。
    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        return calendar
    }

    private func date(_ year: Int, _ month: Int, _ day: Int) -> Date {
        calendar.date(from: DateComponents(year: year, month: month, day: day))!
    }

    @Test("日期键为零填充的 YYYY-MM-DD")
    func dailyKeyIsZeroPadded() {
        let key = HuluPlanetEngine.dailyTaskDateKey(for: date(2026, 3, 7), calendar: calendar)

        #expect(key == "2026-03-07")
    }

    @Test("月份与日期不足两位时补零")
    func dailyKeyPadsSingleDigits() {
        #expect(HuluPlanetEngine.dailyTaskDateKey(for: date(2026, 1, 2), calendar: calendar) == "2026-01-02")
    }

    @Test("不同日期得到不同键")
    func dailyKeyVariesByDate() {
        let first = HuluPlanetEngine.dailyTaskDateKey(for: date(2026, 3, 7), calendar: calendar)
        let second = HuluPlanetEngine.dailyTaskDateKey(for: date(2026, 3, 8), calendar: calendar)

        #expect(first != second)
    }

    @Test("周键格式为 YYYY-Www")
    func weeklyKeyFormat() {
        let key = HuluPlanetEngine.weeklyTaskWeekKey(for: date(2026, 3, 7), calendar: calendar)

        #expect(key.hasPrefix("2026-W"))
        #expect(key.count == 8, "周键应为 8 个字符：\(key)")
    }

    @Test("同一周内不同日期得到相同周键")
    func sameWeekSharesKey() {
        // 2026-03-02 是周一，2026-03-06 是周五，二者同属一个 ISO 周
        let monday = date(2026, 3, 2)
        let friday = date(2026, 3, 6)

        #expect(
            HuluPlanetEngine.weeklyTaskWeekKey(for: monday, calendar: calendar)
                == HuluPlanetEngine.weeklyTaskWeekKey(for: friday, calendar: calendar)
        )
    }

    @Test("周日归属下一周，与周六不同键")
    func sundayBelongsToNextWeek() {
        let saturday = date(2026, 3, 7)
        let sunday = date(2026, 3, 8)

        #expect(
            HuluPlanetEngine.weeklyTaskWeekKey(for: saturday, calendar: calendar)
                != HuluPlanetEngine.weeklyTaskWeekKey(for: sunday, calendar: calendar),
            "ISO 周规则下周日属于新的一周"
        )
    }

    @Test("跨周得到不同周键")
    func differentWeeksDiffer() {
        let thisWeek = date(2026, 3, 7)
        let nextWeek = date(2026, 3, 14)

        #expect(
            HuluPlanetEngine.weeklyTaskWeekKey(for: thisWeek, calendar: calendar)
                != HuluPlanetEngine.weeklyTaskWeekKey(for: nextWeek, calendar: calendar)
        )
    }
}

/// 日常任务变体选择：默认值与持久化
@Suite("HuluPlanetEngine / 任务变体")
struct HuluPlanetEngineVariantTests {
    private func makeDefaults(_ name: String) -> UserDefaults {
        let suite = "HuluPlanetTests.\(name)"
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        return defaults
    }

    @Test("未设置时使用默认变体")
    func unsetVariantUsesDefault() {
        let defaults = makeDefaults("variantUnset")

        #expect(HuluPlanetEngine.selectedDailyTaskVariantID(defaults: defaults) == HuluPlanetEngine.defaultDailyTaskVariantID)
    }

    @Test("设置后可读回")
    func storedVariantIsReadBack() {
        let defaults = makeDefaults("variantStored")
        HuluPlanetEngine.setDailyTaskVariantID("festival-a", defaults: defaults)

        #expect(HuluPlanetEngine.selectedDailyTaskVariantID(defaults: defaults) == "festival-a")
    }

    @Test("空串与纯空白按未设置处理")
    func blankVariantFallsBackToDefault() {
        let defaults = makeDefaults("variantBlank")

        HuluPlanetEngine.setDailyTaskVariantID("", defaults: defaults)
        #expect(HuluPlanetEngine.selectedDailyTaskVariantID(defaults: defaults) == HuluPlanetEngine.defaultDailyTaskVariantID)

        HuluPlanetEngine.setDailyTaskVariantID("   ", defaults: defaults)
        #expect(HuluPlanetEngine.selectedDailyTaskVariantID(defaults: defaults) == HuluPlanetEngine.defaultDailyTaskVariantID)

        HuluPlanetEngine.setDailyTaskVariantID(nil, defaults: defaults)
        #expect(HuluPlanetEngine.selectedDailyTaskVariantID(defaults: defaults) == HuluPlanetEngine.defaultDailyTaskVariantID)
    }

    @Test("读取时修剪首尾空白")
    func storedVariantIsTrimmed() {
        let defaults = makeDefaults("variantTrim")
        HuluPlanetEngine.setDailyTaskVariantID("  festival-b  ", defaults: defaults)

        #expect(HuluPlanetEngine.selectedDailyTaskVariantID(defaults: defaults) == "festival-b")
    }

    @Test("重复设置为幂等")
    func settingVariantIsIdempotent() {
        let defaults = makeDefaults("variantIdempotent")
        HuluPlanetEngine.setDailyTaskVariantID("x", defaults: defaults)
        HuluPlanetEngine.setDailyTaskVariantID("x", defaults: defaults)

        #expect(HuluPlanetEngine.selectedDailyTaskVariantID(defaults: defaults) == "x")
    }

    @Test("不同 suite 之间互不干扰")
    func suitesAreIsolated() {
        let first = makeDefaults("variantIsoA")
        let second = makeDefaults("variantIsoB")
        HuluPlanetEngine.setDailyTaskVariantID("only-a", defaults: first)

        #expect(HuluPlanetEngine.selectedDailyTaskVariantID(defaults: first) == "only-a")
        #expect(HuluPlanetEngine.selectedDailyTaskVariantID(defaults: second) == HuluPlanetEngine.defaultDailyTaskVariantID)
    }
}

/// 日常任务生成（回退实现，不依赖 bundle 资源）
@Suite("HuluPlanetEngine / 日常任务生成")
struct HuluPlanetEngineDailyTaskTests {
    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        return calendar
    }

    private func date(_ day: Int) -> Date {
        calendar.date(from: DateComponents(year: 2026, month: 5, day: day))!
    }

    @Test("每日任务非空且 ID 唯一")
    func dailyTasksAreWellFormed() {
        for day in 1...28 {
            let tasks = HuluPlanetEngine.makeDailyTasks(for: date(day), calendar: calendar, variantID: "test")

            #expect(!tasks.isEmpty, "第 \(day) 天没有生成任务")
            #expect(
                Set(tasks.map(\.id)).count == tasks.count,
                "第 \(day) 天存在重复任务 ID"
            )
            for task in tasks {
                #expect(!task.id.isEmpty)
                #expect(!task.title.isEmpty, "第 \(day) 天的任务 \(task.id) 缺少标题")
            }
        }
    }

    @Test("任务 ID 含日期键，便于跨天区分")
    func taskIDsCarryDateKey() {
        let dateKey = HuluPlanetEngine.dailyTaskDateKey(for: date(9), calendar: calendar)
        let tasks = HuluPlanetEngine.makeDailyTasks(for: date(9), calendar: calendar, variantID: "test")

        for task in tasks {
            #expect(
                task.id.contains(dateKey),
                "任务 \(task.id) 的 ID 未包含日期键 \(dateKey)"
            )
        }
    }

    @Test("同一天重复生成结果稳定")
    func dailyTasksAreDeterministicPerDay() {
        let first = HuluPlanetEngine.makeDailyTasks(for: date(15), calendar: calendar, variantID: "test")
        let second = HuluPlanetEngine.makeDailyTasks(for: date(15), calendar: calendar, variantID: "test")

        #expect(first == second)
    }

    @Test("不同日期生成不同任务")
    func differentDaysDiffer() {
        let first = HuluPlanetEngine.makeDailyTasks(for: date(3), calendar: calendar, variantID: "test")
        let second = HuluPlanetEngine.makeDailyTasks(for: date(4), calendar: calendar, variantID: "test")

        #expect(first.map(\.id) != second.map(\.id))
    }

    @Test("任务初始未标记完成")
    func tasksStartIncomplete() {
        for day in 1...14 {
            for task in HuluPlanetEngine.makeDailyTasks(for: date(day), calendar: calendar, variantID: "test") {
                #expect(task.isCompleted == false, "任务 \(task.id) 初始应为未完成")
            }
        }
    }
}

/// 每周任务生成
@Suite("HuluPlanetEngine / 每周任务生成")
struct HuluPlanetEngineWeeklyTaskTests {
    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        return calendar
    }

    private func date(_ day: Int) -> Date {
        calendar.date(from: DateComponents(year: 2026, month: 5, day: day))!
    }

    @Test("每周任务非空且 ID 唯一")
    func weeklyTasksAreWellFormed() {
        for day in 1..<28 {
            let tasks = HuluPlanetEngine.makeWeeklyTasks(for: date(day), calendar: calendar, variantID: "test")

            #expect(!tasks.isEmpty, "第 \(day) 天所在周没有生成任务")
            #expect(Set(tasks.map(\.id)).count == tasks.count)
            for task in tasks {
                #expect(!task.id.isEmpty)
                #expect(!task.title.isEmpty, "每周任务 \(task.id) 缺少标题")
                #expect(!task.themeTitle.isEmpty, "每周任务 \(task.id) 缺少主题标题")
            }
        }
    }

    @Test("同周内重复生成结果稳定")
    func weeklyTasksAreDeterministicPerWeek() {
        let monday = HuluPlanetEngine.makeWeeklyTasks(for: date(4), calendar: calendar, variantID: "test")
        let friday = HuluPlanetEngine.makeWeeklyTasks(for: date(8), calendar: calendar, variantID: "test")

        #expect(monday == friday, "同一周内应生成相同任务")
    }

    @Test("跨周生成不同任务")
    func differentWeeksDiffer() {
        let first = HuluPlanetEngine.makeWeeklyTasks(for: date(4), calendar: calendar, variantID: "test")
        let second = HuluPlanetEngine.makeWeeklyTasks(for: date(18), calendar: calendar, variantID: "test")

        #expect(first.map(\.id) != second.map(\.id))
    }

    @Test("每周任务初始未标记完成")
    func weeklyTasksStartIncomplete() {
        for task in HuluPlanetEngine.makeWeeklyTasks(for: date(4), calendar: calendar, variantID: "test") {
            #expect(task.isCompleted == false)
        }
    }
}

/// 任务包校验：版本、难度曲线与奖励平衡区间
@Suite("HuluPlanetEngine / 任务包校验")
struct HuluPlanetEnginePackValidationTests {
    private func pack(
        version: Int = 1,
        variants: [[String: Any]]
    ) -> Data {
        try! JSONSerialization.data(withJSONObject: ["version": version, "variants": variants])
    }

    private func variant(id: String, sets: [[String: Any]]) -> [String: Any] {
        ["id": id, "sets": sets]
    }

    private func taskSet(offset: Int, tasks: [[String: Any]]) -> [String: Any] {
        ["offset": offset, "tasks": tasks]
    }

    private func task(
        suffix: String,
        difficulty: Int,
        coins: Int,
        requirement: [String: Any] = ["type": "collectHearts", "count": 1]
    ) -> [String: Any] {
        [
            "suffix": suffix,
            "title": "任务 \(suffix)",
            "difficulty": difficulty,
            "requirement": requirement,
            "reward": ["coins": coins, "energy": 0, "hearts": 0, "materials": 0],
        ]
    }

    @Test("合法任务包通过校验")
    func validPackHasNoIssues() throws {
        let data = pack(variants: [
            variant(id: "default", sets: [
                taskSet(offset: 0, tasks: [task(suffix: "a", difficulty: 1, coins: 10)])
            ])
        ])

        let issues = try HuluPlanetEngine.validateDailyTaskPack(data)

        #expect(issues.isEmpty, "合法包不应有问题：\(issues)")
    }

    @Test("版本号必须大于 0")
    func versionMustBePositive() throws {
        for invalid in [0, -1] {
            let data = pack(version: invalid, variants: [
                variant(id: "default", sets: [taskSet(offset: 0, tasks: [task(suffix: "a", difficulty: 1, coins: 10)])])
            ])
            let issues = try HuluPlanetEngine.validateDailyTaskPack(data)

            #expect(
                issues.contains { $0.path == "version" },
                "版本 \(invalid) 应触发版本校验问题"
            )
        }
    }

    @Test("至少需要一个 variant")
    func variantsMustNotBeEmpty() throws {
        let data = pack(variants: [])

        let issues = try HuluPlanetEngine.validateDailyTaskPack(data)

        #expect(issues.contains { $0.path == "variants" })
    }

    @Test("variant 内至少需要一个任务组")
    func variantNeedsAtLeastOneSet() throws {
        let data = pack(variants: [variant(id: "empty", sets: [])])

        let issues = try HuluPlanetEngine.validateDailyTaskPack(data)

        #expect(issues.contains { $0.path.contains("sets") })
    }

    @Test("任务组不能为空")
    func taskSetMustNotBeEmpty() throws {
        let data = pack(variants: [variant(id: "default", sets: [taskSet(offset: 0, tasks: [])])])

        let issues = try HuluPlanetEngine.validateDailyTaskPack(data)

        #expect(issues.contains { $0.message.contains("任务组不能为空") })
    }

    @Test("奖励价值须落在难度对应的平衡区间")
    func rewardMustMatchDifficulty() throws {
        // 难度 1 的平衡区间为 8...18，1 枚金币远低于下限
        let data = pack(variants: [
            variant(id: "default", sets: [taskSet(offset: 0, tasks: [task(suffix: "a", difficulty: 1, coins: 1)])])
        ])

        let issues = try HuluPlanetEngine.validateDailyTaskPack(data)

        #expect(issues.contains { $0.path.contains("reward") }, "低难度高奖励应触发校验问题")
    }

    @Test("非法 JSON 抛出解码错误")
    func malformedJSONThrows() {
        #expect(throws: (any Error).self) {
            try HuluPlanetEngine.validateDailyTaskPack(Data("not-json".utf8))
        }
    }

    @Test("缺少必要字段的 JSON 抛出解码错误")
    func missingFieldsThrow() {
        #expect(throws: (any Error).self) {
            try HuluPlanetEngine.validateDailyTaskPack(Data(#"{"variants": []}"#.utf8))
        }
    }

    @Test("多个 variant 各自独立校验")
    func multipleVariantsAreValidatedIndependently() throws {
        let data = pack(variants: [
            variant(id: "good", sets: [taskSet(offset: 0, tasks: [task(suffix: "a", difficulty: 1, coins: 10)])]),
            variant(id: "bad", sets: []),
        ])

        let issues = try HuluPlanetEngine.validateDailyTaskPack(data)

        #expect(issues.count == 1)
        #expect(issues[0].path.contains("bad"))
    }

    @Test("校验问题均带非空说明")
    func issuesCarryMessages() throws {
        let data = pack(version: 0, variants: [])

        let issues = try HuluPlanetEngine.validateDailyTaskPack(data)

        #expect(!issues.isEmpty)
        for issue in issues {
            #expect(!issue.path.isEmpty)
            #expect(!issue.message.isEmpty)
        }
    }
}
