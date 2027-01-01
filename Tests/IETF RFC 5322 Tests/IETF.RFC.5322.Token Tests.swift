import ASCII
import Byte
import Cursor
import IETF_RFC_5322
import Testing

private func input(_ text: String) -> ArraySlice<Byte> {
    [Byte](utf8: text)[...]
}

@Suite
struct `IETF.RFC.5322.Token Tests` {

    @Test(.tags(.`section 3.2.1`, .`rule quoted-pair`, .`rule obs-qp`))
    func `the backslash of a quoted pair is not part of the value`() throws {
        var pair = input("\\)x")
        #expect(IETF.RFC.`5322`.QuotedPair.read(&pair)?.byte == Byte(bitPattern: 0x29))
        #expect(pair == input("x"))
        var obsolete = input("\\\u{0}")
        #expect(IETF.RFC.`5322`.QuotedPair.read(&obsolete)?.byte == Byte(bitPattern: 0))
        var alone = input("\\")
        #expect(IETF.RFC.`5322`.QuotedPair.read(&alone) == nil)
        #expect(alone == input("\\"))
    }

    @Test(.tags(.`section 3.2.2`, .`rule CFWS`, .`section 4.2`, .`rule FWS`, .`rule obs-FWS`))
    func `folding white space keeps its spaces and drops its line breaks`() {
        var folded = input(" \r\n \t\r\n x")
        #expect(IETF.RFC.`5322`.Whitespace.Folding.read(&folded)?.text == [Byte](utf8: "  \t "))
        #expect(folded == input("x"))
        var bare = input("\r\nx")
        #expect(IETF.RFC.`5322`.Whitespace.Folding.read(&bare) == nil)
        #expect(bare == input("\r\nx"))
        var lone = input(" \r x")
        #expect(IETF.RFC.`5322`.Whitespace.Folding.read(&lone)?.text == [Byte](utf8: " "))
        #expect(lone == input("\r x"))
    }

    @Test(.tags(.`section 3.2.2`, .`rule CFWS`, .`rule ctext`, .`rule ccontent`, .`rule comment`, .`rule obs-ctext`))
    func `a comment of appendix A.5 is read with its quoted pair and nested comments`() throws {
        var quoted = input("(A nice \\) chap) <")
        #expect(try IETF.RFC.`5322`.Comment.read(&quoted)?.text == "A nice ) chap")
        #expect(quoted == input(" <"))
        var nested = input("(nobody(that I know))  ;")
        #expect(try IETF.RFC.`5322`.Comment.read(&nested)?.text == "nobody(that I know)")
        #expect(try IETF.RFC.`5322`.Comment("a(b)").description == "(a\\(b\\))")
    }

    @Test(.tags(.`rule ctext`, .`rule ccontent`, .`rule comment`, .`rule obs-ctext`))
    func `an unterminated comment is refused`() {
        var open = input("(a (b)")
        #expect(throws: IETF.RFC.`5322`.Token.Error.unterminatedComment) {
            try IETF.RFC.`5322`.Comment.read(&open)
        }
        #expect(open == input("(a (b)"))
    }

    @Test(.tags(.`section 3.2.2`, .`rule CFWS`))
    func `a run of comments and folding is one piece of CFWS`() throws {
        var run = input("\r\n        (a) (b)\r\n  x")
        let read = try IETF.RFC.`5322`.CFWS.read(&run)
        #expect(read?.comments.map(\.text) == ["a", "b"])
        #expect(run == input("x"))
    }

    @Test(.tags(.`section 3.2`, .`section 3.2.3`, .`rule atext`, .`rule atom`, .`rule specials`, .`rule dot-atom-text`, .`rule dot-atom`))
    func `atoms and dot atoms leave out the comments around them`() throws {
        var atom = input("(c) Pete(his account)@silly.test")
        #expect(try IETF.RFC.`5322`.Atom.read(&atom)?.text == "Pete")
        #expect(atom == input("@silly.test"))
        var dotted = input(" silly.test(his host)>")
        #expect(try IETF.RFC.`5322`.DotAtom.read(&dotted)?.text == "silly.test")
        #expect(dotted == input(">"))
        #expect(IETF.RFC.`5322`.isSpecial(.init(unchecked: Byte(bitPattern: 0x40))))
        #expect(!IETF.RFC.`5322`.isSpecial(.init(unchecked: Byte(bitPattern: 0x20))))
    }

    @Test(.tags(.`section 3.2.4`, .`rule qtext`, .`rule qcontent`, .`rule quoted-string`, .`rule obs-qtext`))
    func `the value of a quoted string is its meaning`() throws {
        var quoted = input(" \"Giant; \\\"Big\\\"\r\n Box\" <")
        #expect(try IETF.RFC.`5322`.QuotedString.read(&quoted)?.text == "Giant; \"Big\" Box")
        #expect(quoted == input("<"))
        #expect(try IETF.RFC.`5322`.QuotedString("a \"b\"").description == "\"a \\\"b\\\"\"")
        #expect(throws: IETF.RFC.`5322`.Token.Error.self) { try IETF.RFC.`5322`.QuotedString("a\r\nb") }
    }

    @Test(.tags(.`section 3.2`, .`section 3.2.5`, .`rule word`, .`rule phrase`, .`rule obs-phrase`))
    func `a word is an atom or a quoted string`() throws {
        var word = input("\"Mary Smith\" x")
        #expect(try IETF.RFC.`5322`.Word.read(&word)?.text == "Mary Smith")
        #expect(try IETF.RFC.`5322`.Word.read(&word)?.text == "x")
        var spaced = input("\"a \\\"b\" c")
        #expect(try IETF.RFC.`5322`.Word.read(&spaced)?.description == "\"a \\\"b\"")
        #expect(try IETF.RFC.`5322`.Word.read(&spaced)?.description == "c")
    }

    @Test(.tags(.`section 3.2`, .`section 3.2.5`, .`rule word`, .`rule phrase`, .`rule obs-phrase`))
    func `a phrase takes a period in a name and joins its words by one space`() throws {
        var phrase = input("Joe Q. (the)\r\n Public <")
        #expect(try IETF.RFC.`5322`.Phrase.read(&phrase)?.text == "Joe Q. Public")
        #expect(phrase == input("<"))
        #expect(try IETF.RFC.`5322`.Phrase("Joe Q. Public").description == "\"Joe Q. Public\"")
        #expect(try IETF.RFC.`5322`.Phrase("A Group").description == "A Group")
        #expect(throws: IETF.RFC.`5322`.Token.Error.notGenerable("a\nb")) { try IETF.RFC.`5322`.Phrase("a\nb") }
        var period = input(".x")
        #expect(try IETF.RFC.`5322`.Phrase.read(&period) == nil)
    }

    @Test(.tags(.`section 4.1`, .`rule obs-NO-WS-CTL`, .`rule obs-phrase-list`))
    func `an obsolete phrase list may have empty members`() throws {
        var list = input(", one, (nothing), ,\"two words\",")
        let read = try IETF.RFC.`5322`.Phrase.List.read(&list)
        #expect(read.phrases.map(\.text) == ["one", "two words"])
        #expect(read.description == "one, two words")
        #expect(list.isEmpty)
    }

    @Test
    func `reading that finds nothing or fails takes nothing`() throws {
        var atom = input(" (c) @")
        #expect(try IETF.RFC.`5322`.Atom.read(&atom) == nil)
        #expect(atom == input(" (c) @"))
        var quoted = input(" (c) @")
        #expect(try IETF.RFC.`5322`.QuotedString.read(&quoted) == nil)
        #expect(quoted == input(" (c) @"))
        var phrase = input(" (c) @")
        #expect(try IETF.RFC.`5322`.Phrase.read(&phrase) == nil)
        #expect(phrase == input(" (c) @"))
        var run = input(" (c) (d")
        #expect(throws: IETF.RFC.`5322`.Token.Error.unterminatedComment) { try IETF.RFC.`5322`.CFWS.read(&run) }
        #expect(run == input(" (c) (d"))
        var open = input("\"a")
        #expect(throws: IETF.RFC.`5322`.Token.Error.unterminatedQuotedString) {
            try IETF.RFC.`5322`.QuotedString.read(&open)
        }
        #expect(open == input("\"a"))
        var foreign = input("\"é\"")
        #expect(throws: IETF.RFC.`5322`.Token.Error.self) { try IETF.RFC.`5322`.QuotedString.read(&foreign) }
        #expect(foreign == input("\"é\""))
    }

    @Test
    func `reading an address that fails takes nothing`() {
        for text in ["(c) , ", "(c) ,;"] {
            var list = input(text)
            #expect(throws: IETF.RFC.`5322`.Mailbox.Error.invalidSyntax(text)) {
                try IETF.RFC.`5322`.Address.List.read(&list)
            }
            #expect(list == input(text))
        }
        for text in ["(c) a@", "a <b@x.test", "(a", "a b", "a (b"] {
            var mailbox = input(text)
            #expect(throws: IETF.RFC.`5322`.Mailbox.Error.self) { try IETF.RFC.`5322`.Mailbox.read(&mailbox) }
            #expect(mailbox == input(text))
            var address = input(text)
            #expect(throws: IETF.RFC.`5322`.Mailbox.Error.self) { try IETF.RFC.`5322`.Address.read(&address) }
            #expect(address == input(text))
        }
        for text in [" a..b", " (c", " [a", " a. ", "a(b"] {
            var domain = input(text)
            #expect(throws: IETF.RFC.`5322`.Domain.Error.self) { try IETF.RFC.`5322`.Domain.read(&domain) }
            #expect(domain == input(text))
        }
        for text in [" a..b", " (c", " \"a", " a. "] {
            var part = input(text)
            #expect(throws: IETF.RFC.`5322`.Mailbox.LocalPart.Error.self) {
                try IETF.RFC.`5322`.Mailbox.LocalPart.read(&part)
            }
            #expect(part == input(text))
        }
    }
}
