public import Byte
public import IETF_RFC_1123
import INCITS_4
import Standard_Library_Extensions

#if Coder
    public import ASCII
#else
    import ASCII
#endif

extension IETF.RFC.`5322` {

    @frozen public struct Mailbox: Hashable {

        public let displayName: String?

        public let localPart: LocalPart

        public let domain: IETF.RFC.`1123`.Domain

        public init(
            displayName: String? = nil,
            localPart: LocalPart,
            domain: IETF.RFC.`1123`.Domain
        ) throws(Error) {
            if let displayName {
                let trimmed = String(displayName.trimming(.ascii.whitespaces))
                if let reason = trimmed.rfc5322FieldBodyInjectionReason {
                    throw Error.invalidDisplayName(trimmed, reason: reason)
                }
                self.displayName = trimmed
            } else {
                self.displayName = nil
            }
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

        try self.init(ascii: [Byte](bytes))
    }

    internal init(ascii bytes: [Byte]) throws(Error) {

        let codes: [ASCII.Code]
        do throws(ASCII.Code.Error) {
            var built: [ASCII.Code] = []
            built.reserveCapacity(bytes.count)
            for byte in bytes {
                built.append(try ASCII.Code(byte))
            }
            codes = built
        } catch {
            throw Error.localPart(.nonASCIICharacters)
        }

        let ltOffset = Self.openingAngle(codes)
        let gtOffset = codes.lastIndex(of: ASCII.Code.greaterThanSign)

        if let ltOff = ltOffset, let gtOff = gtOffset, ltOff < gtOff {

            let displayNameCodes = codes[..<ltOff]
            let emailCodes = codes[(ltOff + 1)..<gtOff]

            let displayName: String?
            if !displayNameCodes.isEmpty {
                var trimmedCodes = [ASCII.Code]()
                var foundNonWhitespace = false
                var trailingWhitespace = [ASCII.Code]()

                for code in displayNameCodes {
                    if code == ASCII.Code.space || code == ASCII.Code.htab {
                        if foundNonWhitespace {
                            trailingWhitespace.append(code)
                        }
                    } else {
                        foundNonWhitespace = true
                        trimmedCodes.append(contentsOf: trailingWhitespace)
                        trailingWhitespace.removeAll()
                        trimmedCodes.append(code)
                    }
                }

                if !trimmedCodes.isEmpty {
                    var nameString = String(decoding: trimmedCodes.lazy.map({ $0.underlying }), as: UTF8.self)

                    if nameString.hasPrefix("\"") && nameString.hasSuffix("\"") {
                        nameString = String(nameString.dropFirst().dropLast())
                        nameString = Self.unescapedFromQuotedString(nameString)
                    }

                    displayName = nameString
                } else {
                    displayName = nil
                }
            } else {
                displayName = nil
            }

            guard let atIdx = emailCodes.lastIndex(of: ASCII.Code.commercialAt) else {
                throw Error.missingAtSign
            }

            let localBytes = emailCodes[..<atIdx].map({ $0.byte })
            let domainBytes = emailCodes[(atIdx + 1)...].map({ $0.byte })

            let localPartValue = try Self.parseLocalPart(localBytes)
            let domainValue = try Self.parseDomain(domainBytes)

            try self.init(displayName: displayName, localPart: localPartValue, domain: domainValue)
        } else {

            guard let atIdx = codes.lastIndex(of: ASCII.Code.commercialAt) else {
                throw Error.missingAtSign
            }

            let localBytes = codes[..<atIdx].map({ $0.byte })
            let domainBytes = codes[(atIdx + 1)...].map({ $0.byte })

            let localPartValue = try Self.parseLocalPart(localBytes)
            let domainValue = try Self.parseDomain(domainBytes)

            try self.init(displayName: nil, localPart: localPartValue, domain: domainValue)
        }
    }

    private static func openingAngle(_ codes: [ASCII.Code]) -> Int? {
        var quoted = false
        var escaped = false
        for index in codes.indices {
            if escaped {
                escaped = false
            } else if quoted, codes[index] == ASCII.Code.reverseSolidus {
                escaped = true
            } else if codes[index] == ASCII.Code.quotationMark {
                quoted.toggle()
            } else if !quoted, codes[index] == ASCII.Code.lessThanSign {
                return index
            }
        }
        return quoted ? codes.firstIndex(of: ASCII.Code.lessThanSign) : nil
    }

    private static func parseLocalPart(_ bytes: [Byte]) throws(Error) -> LocalPart {
        do throws(IETF.RFC.`5322`.Mailbox.LocalPart.Error) {
            return try LocalPart(ascii: bytes)
        } catch {
            throw Error.localPart(error)
        }
    }

    private static func parseDomain(_ bytes: [Byte]) throws(Error) -> IETF.RFC.`1123`.Domain {
        do throws(IETF.RFC.`1123`.Domain.Error) {
            return try IETF.RFC.`1123`.Domain(ascii: bytes)
        } catch {
            throw Error.domain(error)
        }
    }
}

extension IETF.RFC.`5322`.Mailbox {

    public var address: String {
        "\(localPart)@\(domain.name)"
    }
}

extension IETF.RFC.`5322`.Mailbox: CustomStringConvertible {

    public var description: String {
        guard let displayName else {
            return address
        }

        let needsQuoting = displayName.contains(where: {
            !$0.ascii.isLetter && !$0.ascii.isDigit && !$0.ascii.isWhitespace
                || $0.asciiValue == nil
        })

        let name = needsQuoting ? "\"\(Self.escapedForQuotedString(displayName))\"" : displayName
        return "\(name) <\(address)>"
    }

    private static func escapedForQuotedString(_ displayName: String) -> String {
        var escaped = ""
        for character in displayName {
            if character == "\\" || character == "\"" {
                escaped.append("\\")
            }
            escaped.append(character)
        }
        return escaped
    }

    private static func unescapedFromQuotedString(_ content: String) -> String {
        var unescaped = ""
        var pending = false
        for character in content {
            if !pending && character == "\\" {
                pending = true
                continue
            }
            unescaped.append(character)
            pending = false
        }
        return unescaped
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
