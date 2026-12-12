#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Foundation
    import Testing
    import Typesetting_File

    extension Allocations {
        static let file: Swift.String = {
            let font = ISO.`14496`.`22`.FontFile(
                data: [],
                head: ISO.`14496`.`22`.HeadTable(unitsPerEm: 1000),
                hhea: ISO.`14496`.`22`.HheaTable(ascender: 800, descender: -200, lineGap: 100, advanceWidthMax: 500, numberOfHMetrics: 2),
                hmtx: ISO.`14496`.`22`.HmtxTable(
                    hMetrics: [
                        ISO.`14496`.`22`.LongHorMetric(advanceWidth: 500, leftSideBearing: 0),
                        ISO.`14496`.`22`.LongHorMetric(advanceWidth: 300, leftSideBearing: 0),
                    ],
                    leftSideBearings: [],
                    numberOfHMetrics: 2
                ),
                maxp: ISO.`14496`.`22`.MaxpTable(numGlyphs: 2),
                cmap: ISO.`14496`.`22`.CmapTable(version: 0, encodingRecords: [], unicodeMapping: [0x20: 1]),
                name: ISO.`14496`.`22`.NameTable(format: 0, nameRecords: [], strings: [:]),
                post: ISO.`14496`.`22`.PostTable(
                    version: ISO.`14496`.`22`.Fixed(integer: 3, fraction: 0),
                    italicAngle: 0,
                    underlinePosition: -100,
                    underlineThickness: 50,
                    isFixedPitch: false
                ),
                loca: ISO.`14496`.`22`.LocaTable(offsets: [0, 0, 0]),
                glyf: ISO.`14496`.`22`.GlyfTable(data: [], tableOffset: 0)
            )
            let path = NSTemporaryDirectory() + "typesetting-allocations.ttf"
            // SAFETY: The font has loca and glyf tables, so it subsets.
            let bytes = try! ISO.`14496`.`22`.FontSubsetter(fontFile: font).subset(characters: [" "])
            FileManager.default.createFile(atPath: path, contents: Data(bytes.map(\.underlying)))
            return path
        }()

        @Test
        func `ISO.14496.22.FontFile.init(reading:)`() {
            Self.record("ISO.`14496`.`22`.FontFile.init(reading:)", expected: 35) {
                do throws(Typesetting.File.Error) { Benchmark.consume(try ISO.`14496`.`22`.FontFile(reading: Self.file)) } catch {}
            }
        }
    }
#endif
