import Byte
import Foundation
import IETF_RFC_5322
import Standard_Library_Extensions_Test_Support
import Testing

@Suite(.hang)
struct `IETF.RFC.5322.Mailbox Corpus Tests` {

    static let repository = "https://github.com/dominicsayers/isemail"
    static let commit = "cfeefc3f2f88cb195053f6a309fa4f640cd369b5"
    static let licence = "BSD-3-Clause, a copy in Fixtures/isemail"

    struct Entry: Decodable, Sendable, CustomTestStringConvertible {
        let id: Int
        let address: String
        let category: String
        let diagnosis: String

        var testDescription: String { "\(id) \(diagnosis)" }

        var bytes: [Byte] {
            address.unicodeScalars
                .map { (0x2400...0x241F).contains($0.value) ? $0.value - 0x2400 : $0.value }
                .compactMap(Unicode.Scalar.init)
                .flatMap { Array(String($0).utf8) }
                .map { Byte(bitPattern: $0) }
        }
    }

    static let hyphenReason =
        "RFC 5322 3.4.1 takes a hyphen anywhere in a dot-atom domain; the host name rule is RFC 1123's, and such a domain is no host"

    static let differences: [Int: String] = [30: hyphenReason, 31: hyphenReason, 102: hyphenReason]

    static func entries() throws -> [Entry] {
        let tests = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        let file = tests.appendingPathComponent("Fixtures/isemail/addresses.json")
        return try JSONDecoder().decode([Entry].self, from: Data(contentsOf: file))
    }

    @Test
    func `the corpus holds all its addresses`() throws {
        #expect(try Self.entries().count == 164)
    }

    @Test(arguments: try entries())
    func `an address of the corpus is read unless the corpus calls it an error`(entry: Entry) throws {
        let isListed = Self.differences[entry.id] != nil
        let isAccepted = (entry.category != "ERR") != isListed
        let mailbox = IETF.RFC.`5322`.Mailbox.read(all: entry.bytes)
        #expect((mailbox != nil) == isAccepted)
        guard let mailbox else { return }
        if isListed { #expect(mailbox.domain.host == nil) }
        guard mailbox.localPart.isGenerable else { return }
        #expect(IETF.RFC.`5322`.Mailbox(rawValue: mailbox.rawValue) == mailbox)
    }
}

extension IETF.RFC.`5322`.Mailbox {
    fileprivate static func read(all bytes: [Byte]) -> Self? {
        do throws(Error) {
            return try Self(ascii: bytes)
        } catch {
            return nil
        }
    }
}
