import Byte

extension IETF.RFC.`5322`.Header {

    static var preferredLineLength: Int { 78 }

    static var maximumLineLength: Int { 998 }

    static func line(named name: String, _ body: String) -> [Byte]? {
        let result = folded(named: name, body)
        let isShort = result.split { $0.bitPattern == 0x0A }
            .allSatisfy { $0.lazy.filter { $0.bitPattern != 0x0D }.count <= maximumLineLength }
        return isShort ? result : nil
    }

    static func folded(named name: String, _ body: String) -> [Byte] {
        let prefix = Array("\(name): ".utf8)
        let bytes = Array(body.utf8)
        let last = bytes.lastIndex(where: { !isFoldingSpace($0) }) ?? bytes.startIndex
        var result = prefix
        result.reserveCapacity(prefix.count + bytes.count)
        var lineStart = 0
        var breakIndex: Int?
        for (position, code) in bytes.enumerated() {
            if isFoldingSpace(code), position < last, let previous = result.last, !isFoldingSpace(previous) {
                breakIndex = result.count
            }
            result.append(code)
            if result.count - lineStart > preferredLineLength, let index = breakIndex {
                result.insert(contentsOf: [0x0D, 0x0A], at: index)
                lineStart = index + 2
                breakIndex = nil
            }
        }
        let firstLine = result.firstIndex(of: 0x0D) ?? result.endIndex
        if firstLine > maximumLineLength, bytes.contains(where: { !isFoldingSpace($0) }) {
            result.insert(contentsOf: [0x0D, 0x0A], at: prefix.index(before: prefix.endIndex))
        }
        return result.map(Byte.init(bitPattern:))
    }

    private static func isFoldingSpace(_ code: UInt8) -> Bool {
        code == 0x20 || code == 0x09
    }
}
