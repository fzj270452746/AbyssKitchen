import Foundation

extension GameDatabase {

    static let recipes: [Recipe] = [
        Recipe(id:"R01", name:"Roasted Bone",          ingredientIDs:["I02"],       priceMultiplier:1.0, unlockLevel:1, baseSatisfaction:40, tags:[.meat],         specialEffect:nil),
        Recipe(id:"R02", name:"Sauteed Mushroom",      ingredientIDs:["I01"],       priceMultiplier:1.0, unlockLevel:1, baseSatisfaction:40, tags:[.plant],        specialEffect:nil),
        Recipe(id:"R03", name:"Roasted Mole Meat",     ingredientIDs:["I05"],       priceMultiplier:1.0, unlockLevel:1, baseSatisfaction:40, tags:[.meat],         specialEffect:nil),
        Recipe(id:"R04", name:"Ghost Meat Jelly",      ingredientIDs:["I09"],       priceMultiplier:1.0, unlockLevel:1, baseSatisfaction:40, tags:[.undead],       specialEffect:nil),
        Recipe(id:"R05", name:"Dragon Blood Smoothie", ingredientIDs:["I08"],       priceMultiplier:1.0, unlockLevel:1, baseSatisfaction:40, tags:[.blood],        specialEffect:nil),
        Recipe(id:"R06", name:"Bone Mushroom Soup",    ingredientIDs:["I02","I01"], priceMultiplier:1.4, unlockLevel:1, baseSatisfaction:70, tags:[.meat,.plant],  specialEffect:nil),
        Recipe(id:"R07", name:"Poison Herb Stew",      ingredientIDs:["I03","I05"], priceMultiplier:1.4, unlockLevel:1, baseSatisfaction:70, tags:[.poison,.meat], specialEffect:nil),
        Recipe(id:"R08", name:"Swamp Poison Jelly",    ingredientIDs:["I04","I03"], priceMultiplier:1.4, unlockLevel:2, baseSatisfaction:70, tags:[.plant,.poison],specialEffect:nil),
        Recipe(id:"R09", name:"Bloody Bat Soup",       ingredientIDs:["I08","I06"], priceMultiplier:1.6, unlockLevel:2, baseSatisfaction:70, tags:[.blood,.meat],  specialEffect:nil),
        Recipe(id:"R10", name:"Ghost Bone Jelly",      ingredientIDs:["I09","I02"], priceMultiplier:1.5, unlockLevel:3, baseSatisfaction:70, tags:[.undead,.meat], specialEffect:nil),
        Recipe(id:"R11", name:"Undead Rot Broth",      ingredientIDs:["I07","I09"], priceMultiplier:1.5, unlockLevel:3, baseSatisfaction:70, tags:[.undead],       specialEffect:nil),
        Recipe(id:"R12", name:"Star Salt Roast",       ingredientIDs:["I05","I10"], priceMultiplier:1.6, unlockLevel:3, baseSatisfaction:70, tags:[.meat,.magic],  specialEffect:nil),
        Recipe(id:"R13", name:"Phoenix Flame Meat",    ingredientIDs:["I11","I05"], priceMultiplier:1.8, unlockLevel:4, baseSatisfaction:70, tags:[.fire,.meat],   specialEffect:nil),
        Recipe(id:"R14", name:"Star Dragon Soup",      ingredientIDs:["I10","I08"], priceMultiplier:1.8, unlockLevel:5, baseSatisfaction:70, tags:[.magic,.blood], specialEffect:nil),
        Recipe(id:"R15", name:"Bat Wing Rot Roll",     ingredientIDs:["I06","I07"], priceMultiplier:1.6, unlockLevel:5, baseSatisfaction:70, tags:[.meat,.undead], specialEffect:nil),
        Recipe(id:"R16", name:"Moonhoney Swamp Jelly", ingredientIDs:["I12","I04"], priceMultiplier:1.9, unlockLevel:6, baseSatisfaction:70, tags:[.sweet,.plant], specialEffect:nil),
        Recipe(id:"R17", name:"Chaos Omni Dish",       ingredientIDs:["I13","ANY"], priceMultiplier:2.2, unlockLevel:4, baseSatisfaction:70, tags:[.chaos],        specialEffect:nil),
        Recipe(id:"R18", name:"Time Stew",             ingredientIDs:["I14","MEAT"],priceMultiplier:2.5, unlockLevel:4, baseSatisfaction:100,tags:[.time,.meat],   specialEffect:.extraCustomer),
        Recipe(id:"R19", name:"Dragon Feast",          ingredientIDs:["I15","I08"], priceMultiplier:3.0, unlockLevel:7, baseSatisfaction:100,tags:[.dragon,.blood], specialEffect:.dragonFeast),
        Recipe(id:"R20", name:"Chaos Genesis Dish",    ingredientIDs:["I13","I11"], priceMultiplier:3.5, unlockLevel:8, baseSatisfaction:100,tags:[.chaos,.fire],  specialEffect:.allSatisfactionBoost),
    ]

    static let customers: [Customer] = [
        Customer(id:"C01", name:"Little Goblin",    unlockLevel:1, preferredTags:[.meat],         tipMin:2,  tipMax:5,   reputationReward:8,  emoji:"👺", specialMechanic:nil),
        Customer(id:"C02", name:"Goblin Boss",      unlockLevel:1, preferredTags:[.meat,.plant],  tipMin:3,  tipMax:8,   reputationReward:10, emoji:"👹", specialMechanic:nil),
        Customer(id:"C03", name:"Skeleton Knight",  unlockLevel:2, preferredTags:[.meat,.undead], tipMin:8,  tipMax:15,  reputationReward:15, emoji:"💀", specialMechanic:nil),
        Customer(id:"C04", name:"Young Vampire",    unlockLevel:3, preferredTags:[.blood],        tipMin:10, tipMax:18,  reputationReward:18, emoji:"🧛", specialMechanic:nil),
        Customer(id:"C05", name:"Vampire Count",    unlockLevel:4, preferredTags:[.blood,.magic], tipMin:20, tipMax:35,  reputationReward:25, emoji:"🦇", specialMechanic:nil),
        Customer(id:"C06", name:"Slime",            unlockLevel:4, preferredTags:[.plant,.sweet], tipMin:5,  tipMax:12,  reputationReward:12, emoji:"🟢", specialMechanic:nil),
        Customer(id:"C07", name:"Ghost Girl",       unlockLevel:5, preferredTags:[.undead],       tipMin:12, tipMax:22,  reputationReward:20, emoji:"👻", specialMechanic:nil),
        Customer(id:"C08", name:"Orc Chef",         unlockLevel:5, preferredTags:[.meat],         tipMin:10, tipMax:20,  reputationReward:18, emoji:"🧌", specialMechanic:.expertBonus),
        Customer(id:"C09", name:"Demon Grunt",      unlockLevel:6, preferredTags:[.fire,.poison], tipMin:15, tipMax:28,  reputationReward:22, emoji:"😈", specialMechanic:nil),
        Customer(id:"C10", name:"Slime King",       unlockLevel:7, preferredTags:[.sweet],        tipMin:18, tipMax:30,  reputationReward:25, emoji:"👑", specialMechanic:nil),
        Customer(id:"C11", name:"Phoenix Envoy",    unlockLevel:8, preferredTags:[.fire,.magic],  tipMin:30, tipMax:50,  reputationReward:35, emoji:"🦅", specialMechanic:.phoenixBonus),
        Customer(id:"C12", name:"Dragon VIP",       unlockLevel:9, preferredTags:[.dragon],       tipMin:60, tipMax:100, reputationReward:50, emoji:"🐉", specialMechanic:.dragonRequired),
    ]

    static func availableCustomers(level: Int) -> [Customer] {
        customers.filter { $0.unlockLevel <= level }
    }

    static func matchRecipe(ingredientIDs: [String]) -> Recipe? {
        let sorted = ingredientIDs.sorted()
        for recipe in recipes {
            if recipe.ingredientIDs.sorted() == sorted { return recipe }
            if recipe.ingredientIDs.contains("ANY") {
                let fixed = recipe.ingredientIDs.filter { $0 != "ANY" }
                if fixed.allSatisfy({ sorted.contains($0) }) { return recipe }
            }
            if recipe.ingredientIDs.contains("MEAT") {
                let fixed = recipe.ingredientIDs.filter { $0 != "MEAT" }
                let meatIDs = ingredients.filter { $0.tags.contains(.meat) }.map { $0.id }
                let remaining = sorted.filter { !fixed.contains($0) }
                if fixed.allSatisfy({ sorted.contains($0) }),
                   remaining.allSatisfy({ meatIDs.contains($0) }) { return recipe }
            }
        }
        return nil
    }
}
