extension Typesetting.Text {
    struct Run {
        let scalars: [Unicode.Scalar]
        let indices: [UInt16]
        let shares: [Double?]
        let starts: [Double]
        let widths: [Double]
        let blank: [Bool]
        let range: Range<Int>
    }
}

extension Typesetting.Text.Run {
    var width: Double {
        guard let last = range.last(where: { !blank[$0] }) else { return 0 }
        return starts[last] - starts[range.lowerBound] + widths[last]
    }
}
