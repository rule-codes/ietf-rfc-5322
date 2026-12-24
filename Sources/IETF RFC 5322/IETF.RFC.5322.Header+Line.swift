import Byte

extension IETF.RFC.`5322`.Header {

    static var preferredLineLength: Int { 78 }

    static var maximumLineLength: Int { 998 }

    static func line(named name: Name, _ body: String) -> [Byte]? {
        let result = folded(named: name, body)
        let isShort = result.split { $0.bitPattern == 0x0A }
            .allSatisfy { $0.lazy.filter { $0.bitPattern != 0x0D }.count <= maximumLineLength }
        return isShort ? result : nil
    }

    static func folded(named name: Name, _ body: String) -> [Byte] {
        let prefix = Array("\(name.description): ".utf8)
        let bytes = Array(body.utf8)
        let last = bytes.lastIndex(where: { !isFoldingSpace($0) }) ?? bytes.startIndex
        let separator = name.foldingSeparator
        var scope = FoldingScope()
        var result = prefix
        result.reserveCapacity(prefix.count + bytes.count)
        var lineStart = 0
        var breakIndex: Int?
        var syntacticIndex: Int?
        if let separator, fitsContinuationLine(bytes, upTo: separator) {
            syntacticIndex = prefix.index(before: prefix.endIndex)
        }
        for (position, code) in bytes.enumerated() {
            if isFoldingSpace(code), position < last, let previous = result.last, !isFoldingSpace(previous) {
                breakIndex = result.count
                if previous == separator, scope.isOutside { syntacticIndex = result.count }
            }
            scope.take(code)
            result.append(code)
            guard result.count - lineStart > preferredLineLength, let index = syntacticIndex ?? breakIndex else {
                continue
            }
            result.insert(contentsOf: [0x0D, 0x0A], at: index)
            lineStart = index + 2
            syntacticIndex = nil
            breakIndex = breakIndex.flatMap { $0 > index ? $0 + 2 : nil }
        }
        let firstLine = result.firstIndex(of: 0x0D) ?? result.endIndex
        if firstLine > maximumLineLength, bytes.contains(where: { !isFoldingSpace($0) }) {
            result.insert(contentsOf: [0x0D, 0x0A], at: prefix.index(before: prefix.endIndex))
        }
        return result.map(Byte.init(bitPattern:))
    }

    private static func fitsContinuationLine(_ bytes: [UInt8], upTo separator: UInt8) -> Bool {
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
