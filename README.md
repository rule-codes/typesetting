# typesetting

Use this package when you set a string in a font at a size and need the result as values: glyph outlines at places in lines, and the measures of the font and of the lines (ascent, descent, leading, cap height, x-height, line widths, the box of the ink).

Class: composition.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/typesetting", branch: "main")`
- `.product(name: "Typesetting", package: "typesetting")`
- `.product(name: "Typesetting File", package: "typesetting")`, which needs `traits: ["File"]` on the `.package` line

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `Typesetting` (library)
- `Typesetting File` (library)

## Traits

- `File`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Typesetting

- `Typesetting` (enum)
- `Typesetting.Error` (enum)
- `Typesetting.Figures` (enum)
- `Typesetting.Figures.Cells` (struct)
- `Typesetting.Glyph` (struct)
- `Typesetting.Level` (enum)
- `Typesetting.Line` (struct)
- `Typesetting.Metrics` (struct)
- `Typesetting.Plane` (typealias)
- `Typesetting.Side` (enum)
- `Typesetting.Space` (enum)
- `Typesetting.Text` (struct)
- `Typesetting.Word` (struct)

### Typesetting_File

- `Typesetting.File` (enum)
- `Typesetting.File.Error` (enum)
