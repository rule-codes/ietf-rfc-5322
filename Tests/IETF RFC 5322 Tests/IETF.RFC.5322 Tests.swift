import ASCII
import Byte
import Cursor
import IETF_RFC_5322
import Testing

@Suite
struct `IETF.RFC.5322 Tests` {

    static let whitespace: Set<UInt8> = [9, 32]

    static let obsoleteControls = Set<UInt8>(1...8).union([11, 12]).union(14...31).union([127])

    private static func accepted(_ reads: (UInt8) -> Bool) -> Set<UInt8> {
        Set((0...255).filter(reads))
    }

    private static func attempt<Value, Failure: Swift.Error>(_ body: () throws(Failure) -> Value?) -> Value? {
        do throws(Failure) {
            return try body()
        } catch {
            return nil
        }
    }

    private static func whole<Value, Failure: Swift.Error>(
        _ codes: [UInt8],
        _ read: (inout ArraySlice<Byte>) throws(Failure) -> Value?
    ) -> Value? {
        var input = codes.map(Byte.init(bitPattern:))[...]
        let value = attempt { () throws(Failure) in try read(&input) }
        return input.isEmpty ? value : nil
    }

    @Test(.tags(.`section 3.2.3`, .`rule atext`, .`rule atom`, .`rule specials`))
    func `atext and specials are the characters of section 3.2.3`() {
        let specials = Set("()<>[]:;@\\,.\"".utf8)
        let letters = Set<UInt8>(0x41...0x5A).union(0x61...0x7A).union(0x30...0x39)
        let atext = letters.union("!#$%&'*+-/=?^_`{|}~".utf8)

        #expect(Set((0...127).filter { IETF.RFC.`5322`.isAtext(ASCII.Code($0)) }) == atext)
        #expect(Set((0...127).filter { IETF.RFC.`5322`.isSpecial(ASCII.Code($0)) }) == specials)
        #expect(Self.accepted { code in Self.whole([code]) { try IETF.RFC.`5322`.Atom.read(&$0) } != nil } == atext)
    }

    @Test(.tags(.`rule ctext`, .`rule ccontent`, .`rule comment`, .`rule obs-ctext`, .`section 4.1`, .`rule obs-NO-WS-CTL`))
    func `a comment holds ctext, white space and the obsolete controls, and writes no control`() {
        let ctext = Set<UInt8>(33...39).union(42...91).union(93...126)
        let read = Self.accepted { code in Self.whole([0x28, code, 0x29]) { try IETF.RFC.`5322`.Comment.read(&$0) } != nil }
        let written = read.filter { code in
            Self.whole([0x28, code, 0x29]) { try IETF.RFC.`5322`.Comment.read(&$0) }?.isGenerable == true
        }

        #expect(read == ctext.union(Self.whitespace).union(Self.obsoleteControls))
        #expect(written == ctext.union(Self.whitespace))
    }

    @Test(.tags(.`section 3.2.4`, .`rule qtext`, .`rule qcontent`, .`rule quoted-string`, .`rule obs-qtext`, .`section 4.1`, .`rule obs-NO-WS-CTL`))
    func `a quoted string holds qtext, white space and the obsolete controls, and writes no control`() {
        let qtext = Set<UInt8>([33]).union(35...91).union(93...126)
        let read = Self.accepted { code in
            Self.whole([0x22, code, 0x22]) { try IETF.RFC.`5322`.QuotedString.read(&$0) } != nil
        }
        let written = read.filter { code in
            Self.whole([0x22, code, 0x22]) { try IETF.RFC.`5322`.QuotedString.read(&$0) }?.isGenerable == true
        }

        #expect(read == qtext.union(Self.whitespace).union(Self.obsoleteControls))
        #expect(written == qtext.union(Self.whitespace))
    }

    @Test(.tags(.`section 4.1`, .`rule obs-NO-WS-CTL`, .`rule domain`, .`rule domain-literal`, .`rule dtext`, .`rule obs-dtext`))
    func `a domain literal holds dtext and the obsolete controls, and writes dtext alone`() {
        let dtext = Set<UInt8>(33...90).union(94...126)
        let literal = { (code: UInt8) in Self.whole([0x5B, code, 0x5D]) { try IETF.RFC.`5322`.Domain.read(&$0) } }
        let read = Self.accepted { literal($0)?.literal?.utf8.elementsEqual([$0]) == true }

        #expect(read == dtext.union(Self.obsoleteControls))
        #expect(read.filter { literal($0)?.isGenerable == true } == dtext)
    }

    @Test(.tags(.`section 3.2.1`, .`rule quoted-pair`, .`rule obs-qp`, .`section 4.1`, .`rule obs-NO-WS-CTL`))
    func `a quoted pair takes any ASCII character, the obsolete ones included`() {
        let read = Self.accepted { code in
            Self.whole([0x5C, code]) { IETF.RFC.`5322`.QuotedPair.read(&$0) }?.byte == Byte(bitPattern: code)
        }

        #expect(read == Set(0...127))
    }

    @Test(.tags(.`section 2.2`, .`rule field-name`, .`rule ftext`))
    func `a field name holds printable characters except the colon`() {
        let ftext = Set<UInt8>(33...57).union(59...126)
        let read = Self.accepted { IETF.RFC.`5322`.Message.Raw.Field(bytes: [$0, 0x3A].map(Byte.init(bitPattern:))).name != nil }

        #expect(read == ftext)
    }

    @Test(.tags(.`section 2.2.1`, .`rule unstructured`, .`rule obs-utext`, .`rule obs-unstruct`))
    func `an unstructured body is read with every ASCII character and written with the printable ones`() throws {
        let header = { (code: UInt8) in
            Self.attempt { try IETF.RFC.`5322`.Message.Raw.Field(bytes: [0x58, 0x3A, 0x61, code, 0x62].map(Byte.init(bitPattern:))).header() }
        }
        let read = Self.accepted { header($0) != nil }
        let kept = read.filter { header($0)?.value.rawValue == String(decoding: [0x61, $0, 0x62], as: UTF8.self) }

        #expect(read == Set(0...127))
        #expect(kept == Set(0...127).subtracting([10]))
        #expect(read.filter { header($0)?.value.isGenerable == true && $0 != 10 } == Set(32...126).union([9]))
    }

    @Test(.tags(.`section 2.3`, .`rule text`, .`rule body`))
    func `a body is made of every character but NUL, CR and LF`() throws {
        let from = try IETF.RFC.`5322`.Message.Originator(from: .init("a@x.test"))
        let made = Self.accepted { code in
            Self.attempt { try IETF.RFC.`5322`.Message(originator: from, date: .init(secondsSinceEpoch: 0), body: [Byte(bitPattern: code)]) } != nil
        }

        #expect(made.filter { $0 < 128 } == Set(1...127).subtracting([10, 13]))
    }

    static let fields = [
        ("Return-Path", "<a@x.test>"), ("Received", "from a by b"),
        ("Resent-Date", "Thu, 1 Jan 1970 00:00:00 +0000"), ("Resent-From", "a@x.test, b@x.test"), ("Resent-Sender", "a@x.test"),
        ("Resent-Reply-To", "b@x.test"), ("Resent-To", "c@x.test"), ("Resent-Cc", "d@x.test"), ("Resent-Bcc", "(c) , "),
        ("Resent-Message-ID", "<1@x.test>"),
        ("Date", "Thu, 1 Jan 1970 00:00:00 +0000"), ("From", "a@x.test, b@x.test"), ("Sender", "a@x.test"), ("Reply-To", "b@x.test"),
        ("To", "c@x.test"), ("Cc", "d@x.test"), ("Bcc", ", (c) ,"), ("Message-ID", "<2@x.test>"),
        ("In-Reply-To", "a phrase <1@x.test>"), ("References", "<1@x.test> \"a phrase\""),
        ("Subject", "one"), ("Comments", "two"), ("Keywords", "three,, four"), ("X-Other", "five"),
    ]

    private static func message(spacing: String?, except left: String? = nil) throws -> IETF.RFC.`5322`.Message {
        let lines = fields.lazy.filter { $0.0 != left }.map { "\($0.0)\($0.0 == spacing ? " \t" : ""): \($0.1)\r\n" }
        return try IETF.RFC.`5322`.Message(ascii: [Byte](utf8: lines.joined()))
    }

    @Test(
        .tags(
            .`section 4.5`,
            .`section 4.5.1`,
            .`section 4.5.2`,
            .`section 4.5.5`,
            .`section 4.5.8`,
            .`rule obs-fields`,
            .`rule obs-orig-date`,
            .`rule obs-from`,
            .`rule obs-sender`,
            .`rule obs-reply-to`,
            .`rule obs-subject`,
            .`rule obs-comments`,
            .`rule obs-keywords`,
            .`rule obs-optional`,
            .`section 4.5.3`,
            .`rule obs-to`,
            .`rule obs-cc`,
            .`rule obs-bcc`,
            .`section 4.5.4`,
            .`rule obs-message-id`,
            .`rule obs-in-reply-to`,
            .`rule obs-references`,
            .`section 4.5.6`,
            .`rule obs-resent-from`,
            .`rule obs-resent-send`,
            .`rule obs-resent-date`,
            .`rule obs-resent-to`,
            .`rule obs-resent-cc`,
            .`rule obs-resent-bcc`,
            .`rule obs-resent-mid`,
            .`rule obs-resent-rply`,
            .`section 4.5.7`,
            .`rule obs-return`,
            .`rule obs-received`
        ),
        arguments: fields.map(\.0)
    )
    func `each field is read with white space before its colon`(_ name: String) throws {
        let plain = try Self.message(spacing: nil)

        #expect(try Self.message(spacing: name) == plain)
        #expect(Self.attempt({ try Self.message(spacing: nil, except: name) }) != plain)
    }

    @Test(
        .tags(
            .`section 3.6.5`,
            .`rule subject`,
            .`rule comments`,
            .`rule keywords`,
            .`section 3.6.8`,
            .`rule optional-field`,
            .`section 4.5`,
            .`section 4.5.1`,
            .`section 4.5.2`,
            .`section 4.5.5`,
            .`section 4.5.8`,
            .`rule obs-fields`,
            .`rule obs-orig-date`,
            .`rule obs-from`,
            .`rule obs-sender`,
            .`rule obs-reply-to`,
            .`rule obs-subject`,
            .`rule obs-comments`,
            .`rule obs-keywords`,
            .`rule obs-optional`,
            .`section 4.5.3`,
            .`rule obs-to`,
            .`rule obs-cc`,
            .`rule obs-bcc`,
            .`section 4.5.4`,
            .`rule obs-message-id`,
            .`rule obs-in-reply-to`,
            .`rule obs-references`
        )
    )
    func `the fields of a whole obsolete message hold what they say`() throws {
        let message = try Self.message(spacing: nil)

        #expect(message.originator.from.addresses.count == 2)
        #expect(message.originator.sender?.description == "a@x.test")
        #expect(message.replyTo?.description == "b@x.test")
        #expect(message.destination.to?.description == "c@x.test")
        #expect(message.destination.cc?.description == "d@x.test")
        #expect(message.destination.bcc?.addresses == [])
        #expect(message.messageId?.description == "<2@x.test>")
        #expect(message.inReplyTo?.description == "<1@x.test>")
        #expect(message.references?.description == "<1@x.test>")
        #expect(message.subject == "one")
        #expect(message.comments == ["two"])
        #expect(message.keywords.map(\.description) == ["three, four"])
        #expect(message.additionalHeaders.map(\.description) == ["X-Other: five"])
        #expect(message.blocks.count == 2)
    }
}
