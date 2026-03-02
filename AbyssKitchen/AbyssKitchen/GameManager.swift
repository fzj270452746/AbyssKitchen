import Foundation

class GameManager {
    static let shared = GameManager()
    private init() { load() }

    // MARK: - 存档
    var save = SaveData()

    private let saveKey = "AbyssKitchenSave"

    func save_() {
        if let data = try? JSONEncoder().encode(save) {
            UserDefaults.standard.set(data, forKey: saveKey)
        }
    }

    func load() {
        if let data = UserDefaults.standard.data(forKey: saveKey),
           let s = try? JSONDecoder().decode(SaveData.self, from: data) {
            save = s
        }
        syncRecipeUnlocks()
    }

    func resetSave() {
        save = SaveData()
        UserDefaults.standard.removeObject(forKey: saveKey)
        syncRecipeUnlocks()
    }

    // MARK: - 当前局状态
    var dailyIngredients: [Ingredient] = []   // 今日转出的食材
    var freeSpinsLeft: Int = 3
    var todayCustomers: [Customer] = []
    var assignments: [String: [Ingredient]] = [:]  // customerID -> 分配的食材
    var activeEvent: SpecialEvent? = nil
    var isFestivalDay: Bool = false
    var extraCustomerActive: Bool = false
}
