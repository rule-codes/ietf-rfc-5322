public import ASCII
import Byte
import Cursor

extension IETF.RFC.`5322` {
    public enum Token {}
}

extension IETF.RFC.`5322`.Token {

    static func peek<Input: Cursor.`Protocol`<Byte, Never>>(_ input: inout Input) -> UInt8? {
        let mark = input.checkpoint
        let byte = input.next()
        input.seek(to: mark)
        return byte?.bitPattern
    }

    static func take<Input: Cursor.`Protocol`<Byte, Never>>(_ code: UInt8, from input: inout Input) -> Bool {
        let mark = input.checkpoint
        guard let byte = input.next(), byte.bitPattern == code else {
            input.seek(to: mark)
            return false
        }
        return true
    }

    static func rest<Input: Cursor.`Protocol`<Byte, Never>>(_ input: inout Input) -> String {
        let mark = input.checkpoint
        var codes: [UInt8] = []
        while let byte = input.next() { codes.append(byte.bitPattern) }
        input.seek(to: mark)
        return String(decoding: codes, as: UTF8.self)
    }

    static func endsList<Input: Cursor.`Protocol`<Byte, Never>>(_ input: inout Input) -> Bool {
        switch peek(&input) {
        case nil, 0x3B, 0x0D, 0x0A: true
        default: false
        }
    }

    @usableFromInline
    static func isControl(_ code: UInt8) -> Bool {
        switch code {
        case 1...8, 11, 12, 14...31, 127: true
        default: false
        }
    }

    @usableFromInline
    static func ascii(_ code: UInt8) -> ASCII.Code {
        ASCII.Code(unchecked: Byte(bitPattern: code & 0x7F))
    }

    static func isGenerable(code: UInt8) -> Bool {
        code == 0x09 || (0x20...0x7E).contains(code)
    }

    static func isGenerable(_ text: some StringProtocol) -> Bool {
        text.utf8.allSatisfy(isGenerable(code:))
    }

    static func generable(_ text: String) -> String {
        guard !isGenerable(text) else { return text }
        return String(decoding: text.utf8.filter(isGenerable(code:)), as: UTF8.self)
    }

    static func quoted(_ text: String, between open: UInt8, and close: UInt8, escaping: Swift::Set<UInt8>) -> String {
        var result = [open]
        result.reserveCapacity(text.utf8.count + 2)
        for code in text.utf8 where isGenerable(code: code) {
            if escaping.contains(code) { result.append(0x5C) }
            result.append(code)
        }
        result.append(close)
        return String(decoding: result, as: UTF8.self)
    }
}
