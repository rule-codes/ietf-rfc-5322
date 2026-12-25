import Byte

extension IETF.RFC.`5322`.Header {

    static var preferredLineLength: Int { 78 }

    static var maximumLineLength: Int { 998 }

    static func fits(named name: Name, _ body: String) -> Bool {
        name.description.utf8.count + ": ".utf8.count + body.utf8.count <= maximumLineLength
            || line(named: name, body) != nil
    }

    static func line(named name: Name, _ body: String) -> [Byte]? {
        let result = folded(named: name, body)
        let isShort = result.split { $0.bitPattern == 0x0A }
            .allSatisfy { $0.lazy.filter { $0.bitPattern != 0x0D }.count <= maximumLineLength }
        return isShort ? result : nil
    }

    static func folded(named name: Name, _ body: String) -> [Byte] {
        let bytes = body.utf8
        let last = bytes.lastIndex(where: { !isFoldingSpace($0) }) ?? bytes.startIndex
        let separator = name.foldingSeparator
        var scope = FoldingScope()
        var result: [Byte] = []
        result.reserveCapacity(name.description.utf8.count + ": ".utf8.count + bytes.count)
        result.append(contentsOf: name.description.utf8.lazy.map(Byte.init(bitPattern:)))
        result.append(Byte(bitPattern: 0x3A))
        let colonEnd = result.count
        result.append(Byte(bitPattern: 0x20))
        var lineStart = 0
        var breakIndex: Int?
        var syntacticIndex: Int?
        if let separator, fitsContinuationLine(bytes, upTo: separator) {
            syntacticIndex = colonEnd
        }
        for position in bytes.indices {
            let code = bytes[position]
            if isFoldingSpace(code), position < last, let previous = result.last?.bitPattern, !isFoldingSpace(previous) {
                breakIndex = result.count
                if previous == separator, scope.isOutside { syntacticIndex = result.count }
            }
            scope.take(code)
            result.append(Byte(bitPattern: code))
            guard result.count - lineStart > preferredLineLength, let index = syntacticIndex ?? breakIndex else {
                continue
            }
            result.insert(contentsOf: [Byte(bitPattern: 0x0D), Byte(bitPattern: 0x0A)], at: index)
            lineStart = index + 2
            syntacticIndex = nil
            breakIndex = breakIndex.flatMap { $0 > index ? $0 + 2 : nil }
        }
        let firstLine = result.firstIndex { $0.bitPattern == 0x0D } ?? result.endIndex
        if firstLine > maximumLineLength, bytes.contains(where: { !isFoldingSpace($0) }) {
            result.insert(contentsOf: [Byte(bitPattern: 0x0D), Byte(bitPattern: 0x0A)], at: colonEnd)
        }
        return result
    }

    private static func fitsContinuationLine(_ bytes: String.UTF8View, upTo separator: UInt8) -> Bool {
        guard let first = bytes.first, !isFoldingSpace(first) else { return false }
        var scope = FoldingScope()
        var length = 1
        for code in bytes {
            length += 1
            guard length <= preferredLineLength else { return false }
            if code == separator, scope.isOutside { break }
            scope.take(code)
        }
        return true
    }

    private static func isFoldingSpace(_ code: UInt8) -> Bool {
        code == 0x20 || code == 0x09
    }
}
