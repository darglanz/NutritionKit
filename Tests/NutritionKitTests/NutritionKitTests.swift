import XCTest
@testable import NutritionKit

final class NutritionKitTests: XCTestCase {
    private func sampleNutrients() throws -> Nutrients {
        try Nutrients(energyKilocalories: 180, proteinGrams: 10, carbohydrateGrams: 20, fatGrams: 5)
    }

    private func sampleFood() throws -> Food {
        Food(name: "Example food", nutrientsPer100Grams: try sampleNutrients())
    }

    func testMassConversions() throws {
        let mass = try Mass(2.5, unit: .kilograms)
        XCTAssertEqual(mass.grams, 2_500, accuracy: 1e-10)
        XCTAssertEqual(try mass.value(in: .milligrams), 2_500_000, accuracy: 1e-8)
        XCTAssertEqual(try Mass(16, unit: .ounces).value(in: .pounds), 1, accuracy: 1e-12)
    }

    func testMassRoundTripEveryUnit() throws {
        for unit in MassUnit.allCases {
            XCTAssertEqual(try Mass(13.5, unit: unit).value(in: unit), 13.5, accuracy: 1e-10)
        }
    }

    func testVolumeConversions() throws {
        let cup = try Volume(1, unit: .usCups)
        XCTAssertEqual(try cup.value(in: .usTablespoons), 16, accuracy: 1e-12)
        XCTAssertEqual(try cup.value(in: .usTeaspoons), 48, accuracy: 1e-12)
        XCTAssertEqual(try Volume(1, unit: .liters).milliliters, 1_000)
    }

    func testVolumeRoundTripEveryUnit() throws {
        for unit in VolumeUnit.allCases {
            XCTAssertEqual(try Volume(13.5, unit: unit).value(in: unit), 13.5, accuracy: 1e-10)
        }
    }

    func testVolumeToMassRequiresActualDensity() throws {
        let volume = try Volume(250)
        XCTAssertEqual(try volume.mass(densityGramsPerMilliliter: 0.8).grams, 200, accuracy: 1e-10)
        XCTAssertThrowsError(try volume.mass(densityGramsPerMilliliter: 0)) {
            XCTAssertEqual($0 as? NutritionError, .invalidPositiveQuantity)
        }
    }

    func testEnergyEstimateKeepsLabelEnergyIndependent() throws {
        let nutrients = try sampleNutrients()
        XCTAssertEqual(try Nutrients.estimatedEnergy(proteinGrams: 10, carbohydrateGrams: 20, fatGrams: 5), 165)
        XCTAssertEqual(nutrients.energyKilocalories, 180)
    }

    func testScaleAllNutrients() throws {
        let scaled = try sampleNutrients().scaled(by: 1.5)
        XCTAssertEqual(scaled.energyKilocalories, 270)
        XCTAssertEqual(scaled.proteinGrams, 15)
        XCTAssertEqual(scaled.carbohydrateGrams, 30)
        XCTAssertEqual(scaled.fatGrams, 7.5)
        XCTAssertEqual(try scaled.scaled(by: 0), .zero)
    }

    func testTotalAndEmptySequence() throws {
        let nutrients = try sampleNutrients()
        XCTAssertEqual(try Nutrients.total([nutrients, nutrients]), try nutrients.scaled(by: 2))
        XCTAssertEqual(try Nutrients.total([] as [Nutrients]), .zero)
    }

    func testFoodMassAndZeroQuantity() throws {
        let food = try sampleFood()
        XCTAssertEqual(try food.nutrients(for: Mass(150)).energyKilocalories, 270)
        XCTAssertEqual(try food.nutrients(for: Mass(0)), .zero)
    }

    func testFoodLabelPerServingNormalization() throws {
        let food = try Food(name: "Example", nutrientsPerServing: sampleNutrients(), servingMass: Mass(50))
        XCTAssertEqual(try food.nutrients(for: Mass(50)), try sampleNutrients())
        XCTAssertEqual(food.nutrientsPer100Grams.energyKilocalories, 360)
        XCTAssertThrowsError(try Food(name: "Invalid", nutrientsPerServing: sampleNutrients(), servingMass: Mass(0)))
    }

    func testRecipeTotalsAndServingSizes() throws {
        let food = try sampleFood()
        let recipe = try Recipe(
            ingredients: [Ingredient(food: food, mass: Mass(100)), Ingredient(food: food, mass: Mass(50))],
            servings: 3
        )
        XCTAssertEqual(try recipe.totalNutrients().energyKilocalories, 270)
        XCTAssertEqual(try recipe.nutrientsPerServing().energyKilocalories, 90)
        XCTAssertEqual(try recipe.nutrientsPerServing().proteinGrams, 5)
    }

    func testRecipeScalingPreservesNutrientsPerServing() throws {
        let recipe = try Recipe(ingredients: [Ingredient(food: sampleFood(), mass: Mass(150))], servings: 3)
        let scaled = try recipe.scaled(toServings: 4.5)
        XCTAssertEqual(scaled.servings, 4.5)
        XCTAssertEqual(scaled.ingredients[0].mass.grams, 225)
        XCTAssertEqual(try scaled.nutrientsPerServing().energyKilocalories, try recipe.nutrientsPerServing().energyKilocalories, accuracy: 1e-10)
    }

    func testEmptyRecipe() throws {
        let recipe = try Recipe(ingredients: [], servings: 1)
        XCTAssertEqual(try recipe.totalNutrients(), .zero)
        XCTAssertEqual(try recipe.nutrientsPerServing(), .zero)
    }

    func testRejectNonFiniteAndNegativeQuantities() throws {
        for value in [-1.0, .infinity, -.infinity, .nan] {
            XCTAssertThrowsError(try Mass(value)) { XCTAssertEqual($0 as? NutritionError, .invalidQuantity) }
            XCTAssertThrowsError(try Volume(value))
            XCTAssertThrowsError(try Nutrients(energyKilocalories: 0, proteinGrams: value, carbohydrateGrams: 0, fatGrams: 0))
            XCTAssertThrowsError(try sampleNutrients().scaled(by: value))
        }
    }

    func testRejectInvalidServings() throws {
        for value in [0.0, -1, .infinity, .nan] {
            XCTAssertThrowsError(try Recipe(ingredients: [], servings: value)) {
                XCTAssertEqual($0 as? NutritionError, .invalidPositiveQuantity)
            }
        }
        let recipe = try Recipe(ingredients: [], servings: 1)
        XCTAssertThrowsError(try recipe.scaled(toServings: 0))
    }

    func testOverflowIsReported() throws {
        let large = Double.greatestFiniteMagnitude
        XCTAssertThrowsError(try Mass(large, unit: .kilograms)) {
            XCTAssertEqual($0 as? NutritionError, .arithmeticOverflow)
        }
        XCTAssertThrowsError(try Nutrients.estimatedEnergy(proteinGrams: large, carbohydrateGrams: 0, fatGrams: 0)) {
            XCTAssertEqual($0 as? NutritionError, .arithmeticOverflow)
        }
        let nutrients = try Nutrients(energyKilocalories: large, proteinGrams: 0, carbohydrateGrams: 0, fatGrams: 0)
        XCTAssertThrowsError(try nutrients.adding(nutrients)) {
            XCTAssertEqual($0 as? NutritionError, .arithmeticOverflow)
        }
        XCTAssertThrowsError(try nutrients.scaled(by: 2))
    }
}
