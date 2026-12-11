extension Typesetting {
    @frozen public enum Level: Sendable, Hashable {
        case baseline

        case ascent

        case descent

        case cap(Double)

        case ex(Double)
    }
}

extension Typesetting.Level {
    public func height(in metrics: Typesetting.Metrics) -> Double {
        switch self {
        case .baseline: 0
        case .ascent: metrics.ascent
        case .descent: -metrics.descent
        case .cap(let share): share * metrics.cap
        case .ex(let share): share * metrics.ex
        }
    }
}
