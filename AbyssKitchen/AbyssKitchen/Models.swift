import Foundation

// MARK: - 食材稀有度
enum IngredientRarity: String, Codable {
    case common, rare, legend
}

// MARK: - 食材类型标签
struct IngredientTag: OptionSet, Codable {
    let rawValue: Int
    static let plant   = IngredientTag(rawValue: 1 << 0)
    static let meat    = IngredientTag(rawValue: 1 << 1)
    static let poison  = IngredientTag(rawValue: 1 << 2)
    static let blood   = IngredientTag(rawValue: 1 << 3)
    static let magic   = IngredientTag(rawValue: 1 << 4)
    static let undead  = IngredientTag(rawValue: 1 << 5)
    static let fire    = IngredientTag(rawValue: 1 << 6)
    static let sweet   = IngredientTag(rawValue: 1 << 7)
    static let chaos   = IngredientTag(rawValue: 1 << 8)
    static let time    = IngredientTag(rawValue: 1 << 9)
    static let dragon  = IngredientTag(rawValue: 1 << 10)
    static let mineral = IngredientTag(rawValue: 1 << 11)
    static let special = IngredientTag(rawValue: 1 << 12)
}

// MARK: - 食材
struct Ingredient: Identifiable, Codable, Equatable {
    let id: String
    let name: String
    let tags: IngredientTag
    let basePrice: Int
    let unlockLevel: Int
    let rarity: IngredientRarity
    let emoji: String
    static func == (lhs: Ingredient, rhs: Ingredient) -> Bool { lhs.id == rhs.id }
}

// MARK: - 菜谱特殊效果
enum RecipeSpecialEffect: String, Codable {
    case extraCustomer, dragonFeast, allSatisfactionBoost
}

// MARK: - 菜谱
struct Recipe: Identifiable, Codable {
    let id: String
    let name: String
    let ingredientIDs: [String]
    let priceMultiplier: Double
    let unlockLevel: Int
    let baseSatisfaction: Int
    let tags: IngredientTag
    let specialEffect: RecipeSpecialEffect?
    var cookCount: Int = 0
    var isUnlocked: Bool = false
}

// MARK: - 顾客特殊机制
enum CustomerSpecialMechanic: String, Codable {
    case phoenixBonus, dragonRequired, expertBonus
}

// MARK: - 顾客
struct Customer: Identifiable, Codable {
    let id: String
    let name: String
    let unlockLevel: Int
    let preferredTags: IngredientTag
    let tipMin: Int
    let tipMax: Int
    let reputationReward: Int
    let emoji: String
    let specialMechanic: CustomerSpecialMechanic?
}

// MARK: - 特殊事件
enum SpecialEvent: String, CaseIterable {
    case harvest, mysteryGuest, accident, festival
    var title: String {
        switch self {
        case .harvest: return "Bountiful Harvest"
        case .mysteryGuest: return "Mystery Guest"
        case .accident: return "Kitchen Accident"
        case .festival: return "Monster Food Festival"
        }
    }
    var desc: String {
        switch self {
        case .harvest: return "Bonus free spin today!"
        case .mysteryGuest: return "Mystery guest arrived — complete their order for a legendary ingredient!"
        case .accident: return "Kitchen accident! Lost a random ingredient."
        case .festival: return "Food festival! Guest demands are higher, but coins are doubled!"
        }
    }
}

// MARK: - IngredientTag 显示辅助
extension IngredientTag {
    private static let tagDescriptions: [(IngredientTag, String)] = [
        (.plant,   "Plant"),
        (.meat,    "Meat"),
        (.poison,  "Poison"),
        (.blood,   "Blood"),
        (.magic,   "Magic"),
        (.undead,  "Undead"),
        (.fire,    "Fire"),
        (.sweet,   "Sweet"),
        (.chaos,   "Chaos"),
        (.time,    "Time"),
        (.dragon,  "Dragon"),
        (.mineral, "Mineral"),
        (.special, "Special"),
    ]

    /// 返回当前组合标签中所有激活标签的英文名列表
    var tagNames: [String] {
        Self.tagDescriptions.compactMap { contains($0.0) ? $0.1 : nil }
    }
}

// MARK: - 存档
struct SaveData: Codable {
    var restaurantLevel: Int = 1
    var reputation: Int = 0
    var coins: Int = 200
    var currentDay: Int = 1
    var unlockedRecipeIDs: [String] = []
    var recipeCookCounts: [String: Int] = [:]
    var hintedRecipeIDs: [String] = []
}
