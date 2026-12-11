extension Typesetting.Figures {
    @frozen public struct Cells: Sendable, Hashable {
        public var punctuation: Double?
        public var symbols: Double?
        public var spaces: Double?

        public init(punctuation: Double? = nil, symbols: Double? = nil, spaces: Double? = nil) {
            self.punctuation = punctuation
            self.symbols = symbols
            self.spaces = spaces
        }
    }
}

extension Typesetting.Figures.Cells {
    public func share(of scalar: Unicode.Scalar) -> Double? {
        if ("0"..."9").contains(scalar) { return 1 }
        switch scalar.properties.generalCategory {
        case .connectorPunctuation, .dashPunctuation, .openPunctuation, .closePunctuation, .initialPunctuation,
            .finalPunctuation, .otherPunctuation:
            return punctuation

        case .mathSymbol, .currencySymbol, .modifierSymbol, .otherSymbol:
            return symbols

        case .spaceSeparator:
            return spaces

        default:
            return nil
        }
    }
}
