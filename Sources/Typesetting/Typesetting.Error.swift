public import ISO_14496_22

extension Typesetting {
    @frozen public enum Error: Swift.Error, Sendable, Hashable {
        case font(ISO.`14496`.`22`.FontFile.ParsingError)

        case outline(ISO.`14496`.`22`.Outline.Error)

        case size

        case measure

        case units

        case tracking
    }
}
