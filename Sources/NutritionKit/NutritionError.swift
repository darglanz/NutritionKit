/// Invalid inputs and arithmetic results are reported rather than silently clamped.
public enum NutritionError: Error, Equatable, Sendable {
    /// A quantity must be finite and at least zero.
    case invalidQuantity
    /// A divisor, serving count or density must be finite and greater than zero.
    case invalidPositiveQuantity
    /// An arithmetic result exceeded the range of finite Double values.
    case arithmeticOverflow
}

enum QuantityValidation {
    static func nonnegative(_ value: Double) throws {
        guard value.isFinite, value >= 0 else {
            throw NutritionError.invalidQuantity
        }
    }

    static func positive(_ value: Double) throws {
        guard value.isFinite, value > 0 else {
            throw NutritionError.invalidPositiveQuantity
        }
    }

    static func result(_ value: Double) throws -> Double {
        guard value.isFinite else {
            throw NutritionError.arithmeticOverflow
        }
        return value
    }
}
