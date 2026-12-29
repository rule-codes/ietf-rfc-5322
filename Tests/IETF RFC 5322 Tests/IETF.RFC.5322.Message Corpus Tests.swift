import Byte
import Foundation
import IETF_RFC_5322
import Standard_Library_Extensions_Test_Support
import Testing

@Suite(.hang)
struct `IETF.RFC.5322.Message Corpus Tests` {

    static let repository = "https://github.com/stalwartlabs/mail-parser"
    static let commit = "71cbf0c9119ce196e7d6585f1e05ed5dbcbb1df4"
    static let licence = "Apache-2.0 or MIT, copies in Fixtures/mail-parser"
    static let leftOut = [
        "legacy/": "left out as a whole",
        "issues/107-image-first.eml": "names a real person",
        "rfc/000.eml": "names real people",
        "rfc/002.eml": "names real people",
        "rfc/003.eml": "names real people",
        "rfc/005.eml": "names real people",
        "thirdparty/014.eml": "holds a real person's address",
        "thirdparty/015.eml": "holds real people's addresses",
    ]

    struct Difference {
        let outcome: String
        let reason: String
        let files: [String]
    }

    static let differences = [
        Difference(
            outcome: "unreadable Date",
            reason: "the day of the week is not that of the date (RFC 5322 3.3)",
            files: [
                "issues/70.eml",
                "malformed/015.eml",
            ]
        ),
        Difference(
            outcome: "unreadable Date",
            reason: "a Date field is cut off inside its time",
            files: [
                "malformed/019.eml"
            ]
        ),
        Difference(
            outcome: "unreadable To",
            reason: "no comma stands after a group (RFC 5322 3.4)",
            files: [
                "issues/98-adjacent-groups.eml",
                "issues/98-group-first.eml",
                "regressions/readme-example.eml",
            ]
        ),
        Difference(
            outcome: "unreadable From",
            reason: "From holds no address: it is empty, a bare word or a placeholder (RFC 5322 3.4)",
            files: [
                "regressions/blank-continuation-in-header-block.eml",
                "regressions/empty-structured-fields.eml",
                "rfc/001.eml",
                "rfc/004.eml",
                "thirdparty/007.eml",
            ]
        ),
        Difference(
            outcome: "invalidName",
            reason: "a field name holds an octet that ftext does not (RFC 5322 3.6.8)",
            files: [
                "regressions/garbage-line-before-fold.eml",
                "regressions/header-block-edge-cases.eml",
                "regressions/header-name-colons-and-blanks.eml",
                "regressions/header-name-form-feed.eml",
                "regressions/header-name-leading-colon.eml",
                "regressions/header-name-nul.eml",
                "regressions/header-name-smuggled-subject.eml",
                "regressions/header-name-space.eml",
                "regressions/header-views.eml",
            ]
        ),
        Difference(
            outcome: "nonASCII Content-Type",
            reason: "octets beyond ASCII are MIME's, which the package leaves out",
            files: [
                "thirdparty/010.eml"
            ]
        ),
        Difference(
            outcome: "missingColon",
            reason: "a header line has no colon (RFC 5322 2.2)",
            files: [
                "malformed/023.eml"
            ]
        ),
        Difference(
            outcome: "missing From",
            reason: "the message has no From field, which RFC 5322 3.6 requires",
            files: [
                "issues/109-charset-quoted.eml",
                "issues/109-charset.eml",
                "issues/109-http-equiv-quot.eml",
                "issues/109-http-equiv.eml",
                "issues/109.eml",
                "issues/156-fallback.eml",
                "issues/156-suffix.eml",
                "issues/156.eml",
                "malformed/000.eml",
                "malformed/001.eml",
                "malformed/002.eml",
                "malformed/003.eml",
                "malformed/004.eml",
                "malformed/005.eml",
                "malformed/006.eml",
                "malformed/007.eml",
                "malformed/008.eml",
                "malformed/009.eml",
                "malformed/010.eml",
                "malformed/011.eml",
                "malformed/012.eml",
                "malformed/013.eml",
                "malformed/014.eml",
                "malformed/016.eml",
                "malformed/018.eml",
                "regressions/alternative-attachment-disposition.eml",
                "regressions/alternative-dropped-footer.eml",
                "regressions/alternative-named-html.eml",
                "regressions/alternative-nested-dropped.eml",
                "regressions/alternative-related-image.eml",
                "regressions/boundary-of-dashes.eml",
                "regressions/close-delimiter-first.eml",
                "regressions/close-delimiter-mid-line.eml",
                "regressions/date-without-final-newline.eml",
                "regressions/date-zone-est.eml",
                "regressions/date-zone-military.eml",
                "regressions/date-zone-ut.eml",
                "regressions/date-zone-z.eml",
                "regressions/decode-problems.eml",
                "regressions/decoding-accessors.eml",
                "regressions/delimiter-rule.eml",
                "regressions/doubly-encoded-message.eml",
                "regressions/empty-nested-message-base64.eml",
                "regressions/empty-nested-message-in-multipart.eml",
                "regressions/empty-nested-message.eml",
                "regressions/empty-part-then-cut-part.eml",
                "regressions/encoded-message-without-header.eml",
                "regressions/fallback-delimiter-after-text.eml",
                "regressions/fallback-delimiter-mid-line.eml",
                "regressions/header-only-no-line-break.eml",
                "regressions/inline-text-with-filename.eml",
                "regressions/inner-headers-cut-by-outer-delimiter.eml",
                "regressions/inner-multipart-closed-by-outer.eml",
                "regressions/missing-close-delimiter.eml",
                "regressions/mixed-calendar.eml",
                "regressions/mixed-disposition.eml",
                "regressions/mixed-image-attachment.eml",
                "regressions/mixed-image-inline.eml",
                "regressions/mixed-image.eml",
                "regressions/mixed-message-inline.eml",
                "regressions/mixed-message.eml",
                "regressions/mixed-pdf-inline.eml",
                "regressions/mixed-pdf.eml",
                "regressions/mixed-text-image-html.eml",
                "regressions/multipart-basic.eml",
                "regressions/nested-encoded-message.eml",
                "regressions/nested-headers-cut-by-delimiter.eml",
                "regressions/nested-inline-message.eml",
                "regressions/nested-multipart-depth.eml",
                "regressions/no-delimiter-close-mid-line.eml",
                "regressions/part-without-blank-line.eml",
                "regressions/related-cid-image-no-disposition.eml",
                "regressions/related-cid-inline-image.eml",
                "regressions/related-disposition.eml",
                "regressions/root-attachment-disposition.eml",
                "regressions/single-text.eml",
                "regressions/subject-and-body.eml",
                "regressions/unopened-multiparts.eml",
                "regressions/unstructured-fields.eml",
                "regressions/unterminated-alternative.eml",
                "regressions/utf16-dangling-byte.eml",
                "regressions/utf7-terminators.eml",
                "regressions/vendor-encoded-words.eml",
                "rfc/007.eml",
                "rfc/008.eml",
                "thirdparty/000.eml",
                "thirdparty/001.eml",
                "thirdparty/002.eml",
                "thirdparty/003.eml",
                "thirdparty/004.eml",
                "thirdparty/005.eml",
                "thirdparty/006.eml",
                "thirdparty/009.eml",
                "thirdparty/013.eml",
            ]
        ),
        Difference(
            outcome: "missing Date",
            reason: "the message has no Date field, which RFC 5322 3.6 requires",
            files: [
                "issues/127.eml",
                "issues/67-alternative.eml",
                "issues/73.eml",
                "issues/98-group-last.eml",
                "issues/98-list.eml",
                "issues/98-mixed.eml",
                "malformed/017.eml",
                "malformed/022.eml",
                "regressions/empty-subject-blanks.eml",
                "regressions/empty-subject-folded.eml",
                "regressions/empty-subject.eml",
                "regressions/fold-after-parameter-equals.eml",
                "regressions/header-name-blanks-before-colon.eml",
                "regressions/single-part-offsets.eml",
                "rfc/006.eml",
            ]
        ),
    ]

    static let folder = URL(fileURLWithPath: #filePath)
        .deletingLastPathComponent()
        .deletingLastPathComponent()
        .appendingPathComponent("Fixtures/mail-parser")

    static func files() throws -> [String] {
        try ["issues", "malformed", "regressions", "rfc", "thirdparty"].flatMap { part in
            try FileManager.default.contentsOfDirectory(atPath: folder.appendingPathComponent(part).path)
                .filter { $0.hasSuffix(".eml") }
                .sorted()
                .map { "\(part)/\($0)" }
        }
    }

    static func outcome(of bytes: [Byte]) -> String {
        do throws(IETF.RFC.`5322`.Message.Raw.Error) {
            _ = try IETF.RFC.`5322`.Message(ascii: bytes)
            return "read"
        } catch {
            return switch error {
            case .missingColon: "missingColon"
            case .invalidName: "invalidName"
            case .nonASCII(let name): "nonASCII \(name.rawValue)"
            case .unreadable(let name): "unreadable \(name.rawValue)"
            case .missing(let name): "missing \(name.rawValue)"
            }
        }
    }

    @Test
    func `the corpus holds all its messages, and each listed one is among them`() throws {
        let files = try Self.files()
        let listed = Self.differences.flatMap(\.files)
        #expect(files.count == 141)
        #expect(Swift::Set(listed).count == listed.count)
        #expect(Swift::Set(listed).isSubset(of: files))
    }

    @Test(arguments: try files())
    func `a message of the corpus is read, or differs as listed`(file: String) throws {
        let bytes = try Data(contentsOf: Self.folder.appendingPathComponent(file)).map { Byte(bitPattern: $0) }
        let expected = Self.differences.first { $0.files.contains(file) }?.outcome ?? "read"
        #expect(Self.outcome(of: bytes) == expected)
    }
}
