extension Typesetting.Text {
    struct Mark {
        let scalar: Unicode.Scalar
        let index: UInt16
        let outline: Typesetting.Plane.Path
        let start: Double
        let width: Double
    }
}

extension Typesetting.Text.Mark {
    var blank: Bool { scalar == " " }

    static func width(of line: ArraySlice<Self>) -> Double {
        guard let first = line.first, let last = line.last(where: { !$0.blank }) else { return 0 }
        return last.start - first.start + last.width
    }
}
