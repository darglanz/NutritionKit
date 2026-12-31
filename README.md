# NutritionKit

A dependency-free Swift library for building accessible nutrition and food-management tools. NutritionKit provides small, composable value types for converting food measurements, calculating nutrients for portions, and scaling recipes.

The goal is to make routine nutrition calculations easier to implement consistently, without requiring a backend, proprietary dataset, or paid API.

## Features

- Type-safe mass and volume conversions, with explicit density for volume-to-mass conversion.
- Energy (kcal), protein, carbohydrates and fat in consistent units.
- Nutrition labels per 100 grams or per serving.
- Ingredient totals and fractional recipe servings.
- General 4/4/9 macronutrient energy estimation, separate from label energy.
- Finite, nonnegative quantity validation; invalid input and overflow throw errors.
- Pure Swift with no network calls, data collection or external dependencies.

## Getting started

Requires Swift 5.9 or later. The package uses only the Swift standard library; it has no Apple-platform framework dependencies.

In Xcode, choose **File → Add Package Dependencies**, enter `https://github.com/darglanz/NutritionKit.git`, and select the main branch during early development.

In another Swift package, add the following package dependency:

```swift
.package(url: "https://github.com/darglanz/NutritionKit.git", branch: "main")
```

Add `.product(name: "NutritionKit", package: "NutritionKit")` to the target's dependencies, then import `NutritionKit`.

## Examples

### Calculate nutrients for a portion

The following food data is fictional and only illustrates the API.

```swift
import NutritionKit

let label = try Nutrients(
    energyKilocalories: 180,
    proteinGrams: 10,
    carbohydrateGrams: 20,
    fatGrams: 5
)

let food = Food(name: "Example food", nutrientsPer100Grams: label)
let portion = try Mass(150, unit: .grams)
let nutrition = try food.nutrients(for: portion)

print(nutrition.energyKilocalories) // 270.0
print(nutrition.proteinGrams)      // 15.0
```

### Convert units and use density

```swift
let mass = try Mass(0.5, unit: .kilograms)
print(mass.grams) // 500.0

let volume = try Volume(250, unit: .milliliters)
// Example density only; use the actual density of your ingredient.
let ingredientMass = try volume.mass(densityGramsPerMilliliter: 0.8)
print(ingredientMass.grams) // 200.0
```

Cups, tablespoons and teaspoons use US customary measurements, not metric cups.

### Scale a recipe

```swift
let recipe = try Recipe(
    ingredients: [
        Ingredient(food: food, mass: Mass(300))
    ],
    servings: 2
)

let largerRecipe = try recipe.scaled(toServings: 5)
let perServing = try largerRecipe.nutrientsPerServing()
print(perServing.energyKilocalories) // 270.0
```

### Estimate energy from macronutrients

```swift
let estimate = try Nutrients.estimatedEnergy(
    proteinGrams: 10,
    carbohydrateGrams: 20,
    fatGrams: 5
)
print(estimate) // 165.0
```

## Design and limitations

NutritionKit is a calculation library, not a food database, medical device, or personalized nutrition recommendation engine. Supply your own food label data and ingredient densities. All masses should use the same edible preparation state as the associated label. Cooking yield and nutrient retention are not modeled. The 4/4/9 calculation is a general approximation and does not account for every energy source or food-label rounding rule. Results use floating-point arithmetic; round only when displaying them.

## Development

```sh
swift test
```

The tests cover conversion round trips, recipe scaling, empty inputs, serving normalization, invalid inputs and overflow.

Contributions are welcome. Please open an issue to discuss API changes and include tests with pull requests. This is an early-stage library; its API may change.

## License

Released under the MIT License. See [LICENSE](LICENSE).
