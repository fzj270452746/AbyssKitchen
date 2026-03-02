import Foundation

// MARK: - Database
struct GameDatabase {

    static let ingredients: [Ingredient] = [
        Ingredient(id:"I01", name:"Wild Mushroom",   tags:[.plant],          basePrice:5,  unlockLevel:1, rarity:.common, emoji:"🍄"),
        Ingredient(id:"I02", name:"Beast Bone",      tags:[.meat],           basePrice:5,  unlockLevel:1, rarity:.common, emoji:"🦴"),
        Ingredient(id:"I03", name:"Poison Herb",     tags:[.plant,.poison],  basePrice:6,  unlockLevel:1, rarity:.common, emoji:"🌿"),
        Ingredient(id:"I04", name:"Swamp Algae",     tags:[.plant],          basePrice:5,  unlockLevel:1, rarity:.common, emoji:"🌱"),
        Ingredient(id:"I05", name:"Mole Meat",       tags:[.meat],           basePrice:7,  unlockLevel:1, rarity:.common, emoji:"🐀"),
        Ingredient(id:"I06", name:"Bat Wing",        tags:[.meat],           basePrice:7,  unlockLevel:2, rarity:.common, emoji:"🦇"),
        Ingredient(id:"I07", name:"Rotten Wheat",    tags:[.plant,.undead],  basePrice:6,  unlockLevel:3, rarity:.common, emoji:"🌾"),
        Ingredient(id:"I08", name:"Dragon Blood",    tags:[.blood,.magic],   basePrice:20, unlockLevel:1, rarity:.rare,   emoji:"🩸"),
        Ingredient(id:"I09", name:"Ghost Meat",      tags:[.meat,.undead],   basePrice:18, unlockLevel:1, rarity:.rare,   emoji:"👻"),
        Ingredient(id:"I10", name:"Star Salt",       tags:[.mineral,.magic], basePrice:22, unlockLevel:2, rarity:.rare,   emoji:"✨"),
        Ingredient(id:"I11", name:"Phoenix Feather", tags:[.special,.fire],  basePrice:25, unlockLevel:4, rarity:.rare,   emoji:"🔥"),
        Ingredient(id:"I12", name:"Moonlight Honey", tags:[.special,.sweet], basePrice:26, unlockLevel:6, rarity:.rare,   emoji:"🍯"),
        Ingredient(id:"I13", name:"Chaos Crystal",   tags:[.magic,.chaos],   basePrice:60, unlockLevel:1, rarity:.legend, emoji:"💎"),
        Ingredient(id:"I14", name:"Time Fruit",      tags:[.special,.time],  basePrice:70, unlockLevel:4, rarity:.legend, emoji:"⏳"),
        Ingredient(id:"I15", name:"Dragon Heart",    tags:[.meat,.dragon],   basePrice:80, unlockLevel:7, rarity:.legend, emoji:"❤️"),
    ]

    static func ingredient(by id: String) -> Ingredient? {
        ingredients.first { $0.id == id }
    }

    static func availableIngredients(level: Int) -> [Ingredient] {
        ingredients.filter { $0.unlockLevel <= level }
    }
}
