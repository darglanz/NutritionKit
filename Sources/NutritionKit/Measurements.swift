/// Units of mass. Ounces and pounds use the international avoirdupois definitions.
public enum MassUnit: CaseIterable, Sendable {
    case milligrams, grams, kilograms, ounces, pounds

    fileprivate var gramsPerUnit: Double {
        switch self {
        case .milligrams: return 0.001
        case .grams: return 1
        case .kilograms: return 1_000
        case .ounces: return 28.349523125
        case .pounds: return 453.59237
        }
    }
}

/// A nonnegative food mass stored in grams.
public struct Mass: Equatable, Sendable {
    public let grams: Double

    public init(_ value: Double, unit: MassUnit = .grams) throws {
        try QuantityValidation.nonnegative(value)
        grams = try QuantityValidation.result(value * unit.gramsPerUnit)
    }

    public func value(in unit: MassUnit) throws -> Double {
        try QuantityValidation.result(grams / unit.gramsPerUnit)
    }

    public func scaled(by multiplier: Double) throws -> Mass {
        try QuantityValidation.nonnegative(multiplier)
        return try Mass(QuantityValidation.result(grams * multiplier))
    }
}

/// Volume units. Teaspoons, tablespoons and cups refer to US customary measures.
public enum VolumeUnit: CaseIterable, Sendable {
    case milliliters, liters, usTeaspoons, usTablespoons, usCups

    fileprivate var millilitersPerUnit: Double {
        switch self {
        case .milliliters: return 1
        case .liters: return 1_000
        case .usTeaspoons: return 4.92892159375
        case .usTablespoons: return 14.78676478125
        case .usCups: return 236.5882365
        }
    }
}

/// A nonnegative volume stored in milliliters.
public struct Volume: Equatable, Sendable {
    public let milliliters: Double

    public init(_ value: Double, unit: VolumeUnit = .milliliters) throws {
        try QuantityValidation.nonnegative(value)
        milliliters = try QuantityValidation.result(value * unit.millilitersPerUnit)
    }

    public func value(in unit: VolumeUnit) throws -> Double {
        try QuantityValidation.result(milliliters / unit.millilitersPerUnit)
    }

    /// Mass depends on the ingredient. Callers must supply its density explicitly.
    public func mass(densityGramsPerMilliliter density: Double) throws -> Mass {
        try QuantityValidation.positive(density)
        return try Mass(QuantityValidation.result(milliliters * density))
    }
}
