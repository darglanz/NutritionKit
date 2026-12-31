/// Energy in kilocalories and macronutrients in grams, for a specified quantity of food.
///
/// Supplied energy is preserved separately from the estimated energy from macros.
/// Labels can differ from that estimate due to rounding and other energy sources.
public struct Nutrients: Equatable, Sendable {
    public let energyKilocalories: Double
    public let proteinGrams: Double
    public let carbohydrateGrams: Double
    public let fatGrams: Double

    private init(
        uncheckedEnergy energy: Double,
        protein: Double,
        carbohydrate: Double,
        fat: Double
    ) {
        energyKilocalories = energy
        proteinGrams = protein
        carbohydrateGrams = carbohydrate
        fatGrams = fat
    }

    public init(
        energyKilocalories: Double,
        proteinGrams: Double,
        carbohydrateGrams: Double,
        fatGrams: Double
    ) throws {
        for value in [energyKilocalories, proteinGrams, carbohydrateGrams, fatGrams] {
            try QuantityValidation.nonnegative(value)
        }
        self.init(
            uncheckedEnergy: energyKilocalories,
            protein: proteinGrams,
            carbohydrate: carbohydrateGrams,
            fat: fatGrams
        )
    }

    public static let zero = Nutrients(
        uncheckedEnergy: 0, protein: 0, carbohydrate: 0, fat: 0
    )

    /// General 4/4/9 energy estimate, not a replacement for measured label energy.
    public static func estimatedEnergy(
        proteinGrams: Double,
        carbohydrateGrams: Double,
        fatGrams: Double
    ) throws -> Double {
        for value in [proteinGrams, carbohydrateGrams, fatGrams] {
            try QuantityValidation.nonnegative(value)
        }
        return try QuantityValidation.result(
            4 * proteinGrams + 4 * carbohydrateGrams + 9 * fatGrams
        )
    }

    public func scaled(by multiplier: Double) throws -> Nutrients {
        try QuantityValidation.nonnegative(multiplier)
        return try Nutrients(
            energyKilocalories: QuantityValidation.result(energyKilocalories * multiplier),
            proteinGrams: QuantityValidation.result(proteinGrams * multiplier),
            carbohydrateGrams: QuantityValidation.result(carbohydrateGrams * multiplier),
            fatGrams: QuantityValidation.result(fatGrams * multiplier)
        )
    }

    public func adding(_ other: Nutrients) throws -> Nutrients {
        try Nutrients(
            energyKilocalories: QuantityValidation.result(energyKilocalories + other.energyKilocalories),
            proteinGrams: QuantityValidation.result(proteinGrams + other.proteinGrams),
            carbohydrateGrams: QuantityValidation.result(carbohydrateGrams + other.carbohydrateGrams),
            fatGrams: QuantityValidation.result(fatGrams + other.fatGrams)
        )
    }

    public static func total<S: Sequence>(_ values: S) throws -> Nutrients where S.Element == Nutrients {
        try values.reduce(.zero) { try $0.adding($1) }
    }
}
