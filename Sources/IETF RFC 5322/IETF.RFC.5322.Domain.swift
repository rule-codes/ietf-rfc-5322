public import Byte
public import Cursor
public import IETF_RFC_1123

extension IETF.RFC.`5322` {
    @frozen public struct Domain: Hashable, Sendable {

        package let form: Form

        public init(_ host: IETF.RFC.`1123`.Domain) {
            self.form = .host(host)
        }

        init(dotAtom text: String) {
            do throws(IETF.RFC.`1123`.Domain.Error) {
                let host = try IETF.RFC.`1123`.Domain(text)
                self.form = host.name == text ? .host(host) : .dotAtom(text)
            } catch {
                self.form = .dotAtom(text)
            }
        }

        init(literal content: String) {
            self.form = .literal(content)
        }
    }
}

extension IETF.RFC.`5322`.Domain {

    public init(_ text: some StringProtocol) throws(Error) {
        var input = ArraySlice<Byte>(text.utf8.lazy.map(Byte.init(bitPattern:)))
        let domain = try Self.read(&input)
        guard IETF.RFC.`5322`.Token.peek(&input) == nil else { throw .invalid(String(text)) }
        self = domain
    }

    public static func read<Input: Cursor.`Protocol`<Byte, Never>>(
        _ input: inout Input
    ) throws(Error) -> Self {
        let start = input.checkpoint
        do throws(IETF.RFC.`5322`.Token.Error) {
            _ = try IETF.RFC.`5322`.CFWS.read(&input)
            if IETF.RFC.`5322`.Token.take(0x5B, from: &input) {
                if let content = Self.content(&input) {
                    _ = try IETF.RFC.`5322`.CFWS.read(&input)
                    return Self(literal: content)
                }
            } else if let first = try IETF.RFC.`5322`.Atom.read(&input) {
                var text = first.text
                var complete = true
                while IETF.RFC.`5322`.Token.take(0x2E, from: &input) {
                    guard let next = try IETF.RFC.`5322`.Atom.read(&input) else {
                        complete = false
                        break
                    }
                    text += "."
                    text += next.text
                }
                if complete { return Self(dotAtom: text) }
            }
        } catch {
            input.seek(to: start)
            throw .token(error)
        }
        input.seek(to: start)
        let rest = IETF.RFC.`5322`.Token.rest(&input)
        throw .invalid(rest)
    }

    private static func content<Input: Cursor.`Protocol`<Byte, Never>>(_ input: inout Input) -> String? {
        var codes: [UInt8] = []
        while true {
            if IETF.RFC.`5322`.Whitespace.Folding.read(&input) != nil { continue }
            if let pair = IETF.RFC.`5322`.QuotedPair.read(&input) {
                codes.append(pair.byte.bitPattern)
                continue
            }
            guard let byte = input.next() else { return nil }
            let code = byte.bitPattern
            if code == 0x5D { return String(decoding: codes, as: UTF8.self) }
            guard (33...90).contains(code) || (94...126).contains(code) || IETF.RFC.`5322`.Token.isControl(code)
            else { return nil }
            codes.append(code)
        }
    }
}

extension IETF.RFC.`5322`.Domain {

    public var name: String {
        switch form {
        case .host(let host): host.name
        case .dotAtom(let text): text
        case .literal(let content): Self.written(content)
        }
    }

    public var host: IETF.RFC.`1123`.Domain? {
        guard case .host(let host) = form else { return nil }
        return host
    }

    public var literal: String? {
        guard case .literal(let content) = form else { return nil }
        return content
    }

    public var isGenerable: Bool {
        guard let literal else { return true }
        return literal.utf8.allSatisfy(Self.isDtext(code:))
    }

    static func isDtext(code: UInt8) -> Bool {
        (33...90).contains(code) || (94...126).contains(code)
    }

    private static func written(_ content: String) -> String {
        var codes: [UInt8] = [0x5B]
        for code in content.utf8 where (33...126).contains(code) {
            if !isDtext(code: code) { codes.append(0x5C) }
            codes.append(code)
        }
        codes.append(0x5D)
        return String(decoding: codes, as: UTF8.self)
    }
}

extension IETF.RFC.`5322`.Domain: CustomStringConvertible {

    public var description: String {
        name
    }
}
