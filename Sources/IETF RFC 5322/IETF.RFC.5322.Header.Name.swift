public import ASCII
public import Byte
import INCITS_4

extension IETF.RFC.`5322`.Header {

    @frozen public struct Name {

        public let rawValue: String

        public init(
            __unchecked: (),
            rawValue: String
        ) {

            self.rawValue = rawValue
        }
    }
}

extension IETF.RFC.`5322`.Header.Name: Hashable {

    public func hash(into hasher: inout Hasher) {
        for code in rawValue.utf8 {
            hasher.combine(Self.folded(code))
        }
        hasher.combine(0xFF as UInt8)
    }

    public static func == (lhs: IETF.RFC.`5322`.Header.Name, rhs: IETF.RFC.`5322`.Header.Name) -> Bool {
        lhs.description.utf8.elementsEqual(rhs.description.utf8) { folded($0) == folded($1) }
    }

    public static func == (lhs: IETF.RFC.`5322`.Header.Name, rhs: Self.RawValue) -> Bool {
        lhs.folded == rhs.lowercased()
    }
}

extension IETF.RFC.`5322`.Header.Name {

    var folded: String {
        rawValue.lowercased()
    }

    private static func folded(_ code: UInt8) -> UInt8 {
        ASCII.Code(unchecked: Byte(bitPattern: code)).lowercased().underlying
    }
}

extension IETF.RFC.`5322`.Header.Name: Swift::RawRepresentable {

    public init?(rawValue: String) {
        do throws(Error) {
            try self.init(rawValue)
        } catch {
            return nil
        }
    }
}

extension IETF.RFC.`5322`.Header.Name: CustomStringConvertible {

    public var description: String {
        rawValue
    }
}

extension IETF.RFC.`5322`.Header.Name {

    public init(_ string: some StringProtocol) throws(Error) {
        try Self.validate(string.utf8.lazy.map(Byte.init(bitPattern:)))
        self.init(__unchecked: (), rawValue: String(string))
    }

    @inlinable
    public init<Bytes: Swift::Collection>(ascii bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {
        try Self.validate(bytes)
        self.init(__unchecked: (), rawValue: String(decoding: bytes, as: UTF8.self))
    }

    @inlinable
    internal static func validate<Bytes: Swift::Collection>(_ bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {

        guard !bytes.isEmpty else {
            throw Error.empty
        }

        for byte in bytes {
            do throws(ASCII.Code.Error) {
                _ = try ASCII.Code(byte)
            } catch {
                throw Error.nonASCII(String(decoding: bytes, as: UTF8.self))
            }
        }

        for byte in bytes {
            let code = ASCII.Code(unchecked: byte)
            guard code.isVisible && code != ASCII.Code.colon else {
                let string = String(decoding: bytes, as: UTF8.self)
                let reason =
                    code == ASCII.Code.colon
                    ? "Field name cannot contain colon"
                    : "Must be printable ASCII except colon"
                throw Error.invalidCharacter(string, code: code, reason: reason)
            }
        }
    }
}

extension IETF.RFC.`5322`.Header.Name {

    public static let from: Self = .init(__unchecked: (), rawValue: "From")

    public static let to: Self = .init(__unchecked: (), rawValue: "To")

    public static let cc: Self = .init(__unchecked: (), rawValue: "Cc")

    public static let bcc: Self = .init(__unchecked: (), rawValue: "Bcc")

    public static let subject: Self = .init(__unchecked: (), rawValue: "Subject")

    public static let date: Self = .init(__unchecked: (), rawValue: "Date")

    public static let messageId: Self = .init(__unchecked: (), rawValue: "Message-ID")

    public static let replyTo: Self = .init(__unchecked: (), rawValue: "Reply-To")

    public static let sender: Self = .init(__unchecked: (), rawValue: "Sender")

    public static let inReplyTo: Self = .init(__unchecked: (), rawValue: "In-Reply-To")

    public static let references: Self = .init(__unchecked: (), rawValue: "References")

    public static let resentFrom: Self = .init(__unchecked: (), rawValue: "Resent-From")

    public static let resentTo: Self = .init(__unchecked: (), rawValue: "Resent-To")

    public static let resentDate: Self = .init(__unchecked: (), rawValue: "Resent-Date")

    public static let resentMessageId: Self = .init(__unchecked: (), rawValue: "Resent-Message-ID")

    public static let resentSender: Self = .init(__unchecked: (), rawValue: "Resent-Sender")

    public static let resentCc: Self = .init(__unchecked: (), rawValue: "Resent-Cc")

    public static let resentBcc: Self = .init(__unchecked: (), rawValue: "Resent-Bcc")

    public static let resentReplyTo: Self = .init(__unchecked: (), rawValue: "Resent-Reply-To")

    public static let comments: Self = .init(__unchecked: (), rawValue: "Comments")

    public static let keywords: Self = .init(__unchecked: (), rawValue: "Keywords")

    public static let returnPath: Self = .init(__unchecked: (), rawValue: "Return-Path")

    public static let received: Self = .init(__unchecked: (), rawValue: "Received")
}

extension IETF.RFC.`5322`.Header.Name {

    public static let xMailer: Self = .init(__unchecked: (), rawValue: "X-Mailer")

    public static let xPriority: Self = .init(__unchecked: (), rawValue: "X-Priority")

    public static let listUnsubscribe: Self = .init(__unchecked: (), rawValue: "List-Unsubscribe")

    public static let listId: Self = .init(__unchecked: (), rawValue: "List-ID")

    public static let precedence: Self = .init(__unchecked: (), rawValue: "Precedence")

    public static let autoSubmitted: Self = .init(__unchecked: (), rawValue: "Auto-Submitted")

    public static let contentDisposition: Self = .init(
        __unchecked: (),
        rawValue: "Content-Disposition"
    )
}

extension IETF.RFC.`5322`.Header.Name {

    public static let xAppleBaseUrl: Self = .init(__unchecked: (), rawValue: "X-Apple-Base-Url")

    public static let xUniversallyUniqueIdentifier: Self = .init(
        __unchecked: (),
        rawValue: "X-Universally-Unique-Identifier"
    )

    public static let xAppleMailRemoteAttachments: Self = .init(
        __unchecked: (),
        rawValue: "X-Apple-Mail-Remote-Attachments"
    )

    public static let xAppleWindowsFriendly: Self = .init(
        __unchecked: (),
        rawValue: "X-Apple-Windows-Friendly"
    )

    public static let xAppleMailSignature: Self = .init(
        __unchecked: (),
        rawValue: "X-Apple-Mail-Signature"
    )

    public static let xUniformTypeIdentifier: Self = .init(
        __unchecked: (),
        rawValue: "X-Uniform-Type-Identifier"
    )
}

#if Coder
    public import ASCII
    public import ASCII_Grammar
    public import Binary
    public import Byte

    extension IETF.RFC.`5322`.Header.Name: ASCII.Parseable {}

    extension IETF.RFC.`5322`.Header.Name: ASCII.Serializable, Binary.Serializable {

        public static func serialize<Buffer: RangeReplaceableCollection>(
            _ value: Self,
            into buffer: inout Buffer
        ) where Buffer.Element == ASCII.Code {
            IETF.RFC.`5322`.Scan.append(value.rawValue, into: &buffer)
        }

        public static func serialize<Buffer: RangeReplaceableCollection>(
            _ value: Self,
            into buffer: inout Buffer
        ) where Buffer.Element == Byte {
            IETF.RFC.`5322`.Scan.append(value.rawValue, into: &buffer)
        }
    }
#endif
