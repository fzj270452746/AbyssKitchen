import Foundation

extension GameManager {

    // MARK: - 每日开始
    func startNewDay() {
        freeSpinsLeft = 3
        dailyIngredients = []
        assignments = [:]
        activeEvent = nil
        isFestivalDay = false
        extraCustomerActive = false

        // 随机特殊事件（20%概率）
        if Int.random(in: 0..<5) == 0 {
            activeEvent = SpecialEvent.allCases.randomElement()
            if activeEvent == .harvest { freeSpinsLeft += 1 }
            if activeEvent == .festival { isFestivalDay = true }
        }

        // 生成今日顾客，数量随等级增长（Lv1-3: 2~3, Lv4-6: 3~4, Lv7+: 4~6）
        let pool = GameDatabase.availableCustomers(level: save.restaurantLevel)
        let lv = save.restaurantLevel
        let baseMin = lv >= 7 ? 4 : lv >= 4 ? 3 : 2
        let baseMax = lv >= 7 ? 6 : lv >= 4 ? 4 : 3
        let maxCount = min(baseMax, pool.count)
        let minCount = min(baseMin, maxCount)
        let count = Int.random(in: minCount...maxCount)
        todayCustomers = Array(pool.shuffled().prefix(count))
    }

    // MARK: - 转动老虎机
    func spin() -> [Ingredient]? {
        guard freeSpinsLeft > 0 || save.coins >= 20 else { return nil }
        if freeSpinsLeft > 0 {
            freeSpinsLeft -= 1
        } else {
            save.coins -= 20
        }
        let result = rollSlot()
        dailyIngredients.append(contentsOf: result)
        // 厨房事故：随机移除一个
        if activeEvent == .accident && !dailyIngredients.isEmpty {
            activeEvent = nil
            dailyIngredients.remove(at: Int.random(in: 0..<dailyIngredients.count))
        }
        save_()
        return result
    }

    private func rollSlot() -> [Ingredient] {
        var result: [Ingredient] = []
        for _ in 0..<3 {
            result.append(randomIngredient())
        }
        return result
    }

    private func randomIngredient() -> Ingredient {
        let pool = GameDatabase.availableIngredients(level: save.restaurantLevel)
        let r = Int.random(in: 0..<100)
        let rarity: IngredientRarity = r < 60 ? .common : r < 90 ? .rare : .legend
        let filtered = pool.filter { $0.rarity == rarity }
        return filtered.isEmpty ? pool.randomElement()! : filtered.randomElement()!
    }
}
