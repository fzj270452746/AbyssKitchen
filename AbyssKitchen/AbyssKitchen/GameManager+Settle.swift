import Foundation

extension GameManager {

    // MARK: - 结算
    struct DayResult {
        var customerResults: [CustomerResult]
        var totalCoins: Int
        var reputationChange: Int
        var levelUp: Bool
        var newLevel: Int
        var bonusIngredient: Ingredient?
    }

    struct CustomerResult {
        var customer: Customer
        var recipe: Recipe?
        var satisfaction: Int   // 0~100
        var coinsEarned: Int
        var reputationEarned: Int
        var tip: Int
        var walkedOut: Bool
    }

    func settle() -> DayResult {
        var results: [CustomerResult] = []
        var totalCoins = 0
        var totalRep = 0
        var bonusIngredient: Ingredient? = nil

        for customer in todayCustomers {
            let assigned = assignments[customer.id] ?? []
            var result = calculateCustomerResult(customer: customer, ingredients: assigned)

            // 美食节：金币翻倍
            if isFestivalDay { result.coinsEarned *= 2; result.tip *= 2 }

            // 凤凰使者奖励
            if customer.specialMechanic == .phoenixBonus && result.satisfaction >= 90 {
                let rares = GameDatabase.ingredients.filter { $0.rarity == .rare }
                bonusIngredient = rares.randomElement()
                if let b = bonusIngredient { dailyIngredients.append(b) }
            }

            totalCoins += result.coinsEarned + result.tip
            totalRep += result.reputationEarned
            results.append(result)
        }

        // 神秘顾客：额外传说食材
        if activeEvent == .mysteryGuest {
            let legends = GameDatabase.ingredients.filter { $0.rarity == .legend }
            bonusIngredient = legends.randomElement()
        }

        save.coins += totalCoins
        let oldLevel = save.restaurantLevel
        save.reputation = max(0, save.reputation + totalRep)
        save.currentDay += 1
        checkLevelUp()
        let levelUp = save.restaurantLevel > oldLevel
        syncRecipeUnlocks()
        save_()

        return DayResult(
            customerResults: results,
            totalCoins: totalCoins,
            reputationChange: totalRep,
            levelUp: levelUp,
            newLevel: save.restaurantLevel,
            bonusIngredient: bonusIngredient
        )
    }

    private func calculateCustomerResult(customer: Customer, ingredients: [Ingredient]) -> CustomerResult {
        // 龙族贵宾：无龙族心脏直接离场
        if customer.specialMechanic == .dragonRequired {
            let hasDragon = ingredients.contains { $0.id == "I15" }
            if !hasDragon {
                save.reputation = max(0, save.reputation - 20)
                return CustomerResult(customer: customer, recipe: nil, satisfaction: 0,
                                      coinsEarned: 0, reputationEarned: -20, tip: 0, walkedOut: true)
            }
        }

        let recipe = GameDatabase.matchRecipe(ingredientIDs: ingredients.map { $0.id })
        var satisfaction = recipe?.baseSatisfaction ?? 20

        // 偏好加成
        if let r = recipe {
            if !r.tags.intersection(customer.preferredTags).isEmpty {
                satisfaction += Int.random(in: 20...30)
            }
            // 半兽人厨师：普通精品额外+10%
            if customer.specialMechanic == .expertBonus && r.tags.contains(.magic) {
                satisfaction += 10
            }
        }

        // 美食节：满意度要求提高（基础-10）
        if isFestivalDay { satisfaction = max(0, satisfaction - 10) }

        satisfaction = min(100, satisfaction)

        let price: Int
        if let r = recipe {
            let base = ingredients.reduce(0) { $0 + (GameDatabase.ingredient(by: $1.id)?.basePrice ?? 0) }
            price = Int(Double(base) * r.priceMultiplier)
        } else {
            price = ingredients.reduce(0) { $0 + (GameDatabase.ingredient(by: $1.id)?.basePrice ?? 0) }
        }

        let tip = satisfaction >= 80 ? Int.random(in: customer.tipMin...customer.tipMax) : 0
        let rep = satisfaction >= 60 ? customer.reputationReward : -Int.random(in: 5...15)

        return CustomerResult(customer: customer, recipe: recipe, satisfaction: satisfaction,
                              coinsEarned: price, reputationEarned: rep, tip: tip, walkedOut: false)
    }

    private func checkLevelUp() {
        let thresholds = levelThresholds()
        while save.restaurantLevel < thresholds.count &&
              save.reputation >= thresholds[save.restaurantLevel] {
            save.restaurantLevel += 1
        }
    }

    func levelThresholds() -> [Int] {
        var t = [0, 100]
        for i in 2...12 {
            t.append(Int(Double(t[i-1]) * 1.5))
        }
        return t
    }

    func reputationForNextLevel() -> Int {
        let t = levelThresholds()
        guard save.restaurantLevel < t.count else { return 0 }
        return t[save.restaurantLevel]
    }

    func syncRecipeUnlocks() {
        // 初始解锁 level 1 菜谱
        for i in 0..<GameDatabase.recipes.count {
            let r = GameDatabase.recipes[i]
            if r.unlockLevel <= save.restaurantLevel {
                if !save.unlockedRecipeIDs.contains(r.id) {
                    save.unlockedRecipeIDs.append(r.id)
                }
            }
        }
    }
}
