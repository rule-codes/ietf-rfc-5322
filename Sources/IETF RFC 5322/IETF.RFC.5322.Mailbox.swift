public import Byte
public import Cursor
public import IETF_RFC_1123
import INCITS_4
import Standard_Library_Extensions

#if Coder
    public import ASCII
    public import ASCII_Grammar
#else
    import ASCII
#endif

extension IETF.RFC.`5322` {

    @frozen public struct Mailbox: Hashable, Sendable {

        public let displayName: String?

        public let localPart: LocalPart

        public let domain: IETF.RFC.`5322`.Domain

        public init(
            displayName: String? = nil,
            localPart: LocalPart,
            domain: IETF.RFC.`5322`.Domain
        ) throws(Error) {
            var name: String?
            if let displayName {
                let trimmed = String(displayName.trimming(.ascii.whitespaces))
                if let reason = trimmed.rfc5322FieldBodyInjectionReason {
                    throw Error.invalidDisplayName(trimmed, reason: reason)
                }
                if !trimmed.isEmpty { name = trimmed }
            }
            self.init(read: name, localPart: localPart, domain: domain)
        }

        @_disfavoredOverload
        public init(
            displayName: String? = nil,
            localPart: LocalPart,
            domain: IETF.RFC.`1123`.Domain
        ) throws(Error) {
            try self.init(
                displayName: displayName,
                localPart: localPart,
                domain: IETF.RFC.`5322`.Domain(domain)
            )
        }

        init(read displayName: String?, localPart: LocalPart, domain: IETF.RFC.`5322`.Domain) {
            self.displayName = displayName
            self.localPart = localPart
            self.domain = domain
        }
    }
}

extension IETF.RFC.`5322`.Mailbox {

    public init(_ string: some StringProtocol) throws(Error) {
        try self.init(ascii: string.utf8.map(Byte.init(bitPattern:)))
    }

    public init<Bytes: Swift::Collection>(ascii bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {
        let bytes = [Byte](bytes)
        guard bytes.allSatisfy({ $0.bitPattern < 0x80 }) else {
            throw Error.localPart(.nonASCIICharacters)
        }
        var input = ArraySlice(bytes)
        let mailbox = try Self.read(&input)
        guard input.isEmpty else {
            throw Error.invalidSyntax(String(decoding: bytes, as: UTF8.self))
        }
        self = mailbox
    }

    public static func read<Input: Cursor.`Protocol`<Byte, Never>>(
        _ input: inout Input
    ) throws(Error) -> Self {
        let start = input.checkpoint
        do throws(Error) {
            let angled: Bool
            let name: String?
            do throws(IETF.RFC.`5322`.Token.Error) {
                _ = try IETF.RFC.`5322`.CFWS.read(&input)
                let phrase = try IETF.RFC.`5322`.Phrase.read(&input)
                angled = IETF.RFC.`5322`.Token.take(0x3C, from: &input)
                name = phrase.flatMap { $0.text.isEmpty ? nil : $0.text }
                if angled { try Self.route(&input) }
            } catch {
                throw .token(error)
            }
            guard angled else {
                input.seek(to: start)
                let (localPart, domain) = try Self.address(&input)
                return Self(read: nil, localPart: localPart, domain: domain)
            }
            let (localPart, domain) = try Self.address(&input)
            guard IETF.RFC.`5322`.Token.take(0x3E, from: &input) else {
                throw .invalidSyntax(IETF.RFC.`5322`.Token.rest(&input))
            }
            do throws(IETF.RFC.`5322`.Token.Error) {
                _ = try IETF.RFC.`5322`.CFWS.read(&input)
            } catch {
                throw .token(error)
            }
            return Self(read: name, localPart: localPart, domain: domain)
        } catch {
            input.seek(to: start)
            throw error
        }
    }

    private static func address<Input: Cursor.`Protocol`<Byte, Never>>(
        _ input: inout Input
    ) throws(Error) -> (LocalPart, IETF.RFC.`5322`.Domain) {
        let start = input.checkpoint
        let rest = IETF.RFC.`5322`.Token.rest(&input)
        let localPart: LocalPart
        do throws(LocalPart.Error) {
            localPart = try LocalPart.read(&input)
        } catch {
            guard rest.utf8.contains(0x40) else { throw .missingAtSign }
            throw .localPart(error)
        }
        guard IETF.RFC.`5322`.Token.take(0x40, from: &input) else {
            input.seek(to: start)
            guard rest.utf8.contains(0x40) else { throw .missingAtSign }
            throw .localPart(LocalPart.fault(in: [Byte](rest.utf8.lazy.map(Byte.init(bitPattern:)))))
        }
        do throws(IETF.RFC.`5322`.Domain.Error) {
            return (localPart, try IETF.RFC.`5322`.Domain.read(&input))
        } catch {
            throw .domain(error)
        }
    }

    private static func route<Input: Cursor.`Protocol`<Byte, Never>>(
        _ input: inout Input
    ) throws(IETF.RFC.`5322`.Token.Error) {
        let start = input.checkpoint
        repeat {
            _ = try IETF.RFC.`5322`.CFWS.read(&input)
        } while IETF.RFC.`5322`.Token.take(0x2C, from: &input)
        guard IETF.RFC.`5322`.Token.take(0x40, from: &input), Self.hop(&input) else {
            input.seek(to: start)
            return
        }
        while IETF.RFC.`5322`.Token.take(0x2C, from: &input) {
            _ = try IETF.RFC.`5322`.CFWS.read(&input)
            if IETF.RFC.`5322`.Token.take(0x40, from: &input), !Self.hop(&input) { break }
        }
        guard IETF.RFC.`5322`.Token.take(0x3A, from: &input) else {
            input.seek(to: start)
            return
        }
    }

    private static func hop<Input: Cursor.`Protocol`<Byte, Never>>(_ input: inout Input) -> Bool {
        do throws(IETF.RFC.`5322`.Domain.Error) {
            _ = try IETF.RFC.`5322`.Domain.read(&input)
            return true
        } catch {
            return false
        }
    }
}

extension IETF.RFC.`5322`.Mailbox {

    public var address: String {
        "\(localPart)@\(domain.name)"
    }

    public var isGenerable: Bool {
        localPart.isGenerable && domain.isGenerable
            && IETF.RFC.`5322`.Token.isGenerable(displayName ?? "")
    }
}

extension IETF.RFC.`5322`.Mailbox: CustomStringConvertible {

    public var description: String {
        guard let displayName else {
            return address
        }
        return "\(IETF.RFC.`5322`.Phrase(read: displayName)) <\(address)>"
    }
}

extension IETF.RFC.`5322`.Mailbox: Swift::RawRepresentable {

    public var rawValue: String {
        description
    }

    public init?(rawValue: String) {
        do throws(Error) {
            try self.init(rawValue)
        } catch {
            return nil
        }
    }
}

#if Coder
    public import Binary
    public import Byte

    extension IETF.RFC.`5322`.Mailbox: ASCII.Parseable {}

    extension IETF.RFC.`5322`.Mailbox: ASCII.Serializable, Binary.Serializable {

        public static func serialize<Buffer: RangeReplaceableCollection>(
            _ value: Self,
            into buffer: inout Buffer
        ) where Buffer.Element == ASCII.Code {
            IETF.RFC.`5322`.Scan.append(value.description, into: &buffer)
        }

        public static func serialize<Buffer: RangeReplaceableCollection>(
            _ value: Self,
            into buffer: inout Buffer
        ) where Buffer.Element == Byte {
            IETF.RFC.`5322`.Scan.append(value.description, into: &buffer)
        }
    }
#endif
