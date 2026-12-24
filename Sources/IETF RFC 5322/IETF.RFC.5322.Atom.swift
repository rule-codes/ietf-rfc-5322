import ASCII
public import Byte
public import Cursor

extension IETF.RFC.`5322` {
    @frozen public struct Atom: Hashable, Sendable {

        public let text: String

        public init(_ text: some StringProtocol) throws(IETF.RFC.`5322`.Token.Error) {
            guard Self.isText(text) else { throw .notGenerable(String(text)) }
            self.text = String(text)
        }

        init(read text: String) {
            self.text = text
        }
    }
}

extension IETF.RFC.`5322`.Atom {

    static func isText(_ text: some StringProtocol) -> Bool {
        !text.isEmpty && text.utf8.allSatisfy(isText(code:))
    }

    static func isText(code: UInt8) -> Bool {
        code < 0x80 && IETF.RFC.`5322`.isAtext(ASCII.Code(unchecked: Byte(bitPattern: code)))
    }

    static func run<Input: Cursor.`Protocol`<Byte, Never>>(_ input: inout Input) -> String {
        var codes: [UInt8] = []
        while true {
            let mark = input.checkpoint
            guard let byte = input.next(), isText(code: byte.bitPattern) else {
                input.seek(to: mark)
                return String(decoding: codes, as: UTF8.self)
            }
            codes.append(byte.bitPattern)
        }
    }

    public static func read<Input: Cursor.`Protocol`<Byte, Never>>(
        _ input: inout Input
    ) throws(IETF.RFC.`5322`.Token.Error) -> Self? {
        let start = input.checkpoint
        _ = try IETF.RFC.`5322`.CFWS.read(&input)
        let text = run(&input)
        guard !text.isEmpty else {
            input.seek(to: start)
            return nil
        }
        _ = try IETF.RFC.`5322`.CFWS.read(&input)
        return Self(read: text)
    }
}

extension IETF.RFC.`5322`.Atom: CustomStringConvertible {

    public var description: String {
        text
    }
}
