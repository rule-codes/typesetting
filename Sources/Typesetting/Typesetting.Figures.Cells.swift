extension Typesetting.Figures {
    @frozen public struct Cells: Hashable {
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
        if scalar >= "0", scalar <= "9" { return 1 }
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
