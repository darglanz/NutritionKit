/// A food label with nutrient data normalized to 100 grams of the same food.
public struct Food: Equatable, Sendable {
    public let name: String
    public let nutrientsPer100Grams: Nutrients

    public init(name: String, nutrientsPer100Grams: Nutrients) {
        self.name = name
        self.nutrientsPer100Grams = nutrientsPer100Grams
    }

    /// Convert a food label expressed per serving into a per-100-gram label.
    public init(name: String, nutrientsPerServing: Nutrients, servingMass: Mass) throws {
        try QuantityValidation.positive(servingMass.grams)
        let factor = try QuantityValidation.result(100 / servingMass.grams)
        self.init(name: name, nutrientsPer100Grams: try nutrientsPerServing.scaled(by: factor))
    }

    /// Calculate nutrients for a specified edible mass of the same food.
    public func nutrients(for mass: Mass) throws -> Nutrients {
        try nutrientsPer100Grams.scaled(by: mass.grams / 100)
    }
}

/// A specified mass of a particular food.
public struct Ingredient: Equatable, Sendable {
    public let food: Food
    public let mass: Mass

    public init(food: Food, mass: Mass) {
        self.food = food
        self.mass = mass
    }

    public func nutrients() throws -> Nutrients {
        try food.nutrients(for: mass)
    }

    public func scaled(by multiplier: Double) throws -> Ingredient {
        Ingredient(food: food, mass: try mass.scaled(by: multiplier))
    }
}

/// A collection of ingredients with a positive serving count.
/// Servings may be fractional; scaling changes ingredient amounts, not nutrient
/// density. Cooking loss, preparation and nutrient retention are not modeled.
public struct Recipe: Equatable, Sendable {
    public let ingredients: [Ingredient]
    public let servings: Double

    public init(ingredients: [Ingredient], servings: Double) throws {
        try QuantityValidation.positive(servings)
        self.ingredients = ingredients
        self.servings = servings
    }

    public func totalNutrients() throws -> Nutrients {
        try ingredients.reduce(.zero) { total, ingredient in
            try total.adding(ingredient.nutrients())
        }
    }

    public func nutrientsPerServing() throws -> Nutrients {
        try totalNutrients().scaled(by: QuantityValidation.result(1 / servings))
    }

    public func scaled(toServings count: Double) throws -> Recipe {
        try QuantityValidation.positive(count)
        let multiplier = try QuantityValidation.result(count / servings)
        return try Recipe(
            ingredients: ingredients.map { try $0.scaled(by: multiplier) },
            servings: count
        )
    }
}
