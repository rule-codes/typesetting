extension Typesetting {
    @frozen public enum Figures: Sendable, Hashable {
        case proportional

        case tabular

        case cells(Cells)
    }
}

extension Typesetting.Figures {
    public func share(of scalar: Unicode.Scalar) -> Double? {
        switch self {
        case .proportional: return nil
        case .tabular: return Cells().share(of: scalar)
        case .cells(let cells): return cells.share(of: scalar)
        }
    }
}
