# ietf-rfc-5322

An independent implementation of IETF RFC 5322. Not affiliated with, endorsed by or certified by the IETF.

Use this package when you need to read or write the parts of an email message as RFC 5322 defines them: mailboxes, header fields, the Date field, Message-IDs, or a whole message ready to send.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

Only this package's own tests cover it: no public test program and no public test data does.

## Install

- `.package(url: "https://github.com/rule-codes/ietf-rfc-5322", branch: "main")`
- `.product(name: "IETF RFC 5322", package: "ietf-rfc-5322")`
- `.product(name: "IETF RFC 5322 Foundation Integration", package: "ietf-rfc-5322")`
- `.product(name: "IETF RFC 5322 ISO 8601", package: "ietf-rfc-5322")`, which needs `traits: ["ISO_8601"]` on the `.package` line

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `IETF RFC 5322` (library)
- `IETF RFC 5322 Foundation Integration` (library)
- `IETF RFC 5322 ISO 8601` (library)

## Traits

- `Coder`
- `ISO_8601`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### IETF_RFC_5322

- `IETF.RFC.5322` (enum)
- `IETF.RFC.5322.Address` (enum)
- `IETF.RFC.5322.Address.List` (struct)
- `IETF.RFC.5322.Atom` (struct)
- `IETF.RFC.5322.CFWS` (struct)
- `IETF.RFC.5322.Comment` (struct)
- `IETF.RFC.5322.DateTime` (struct)
- `IETF.RFC.5322.DateTime.Coder` (struct)
- `IETF.RFC.5322.DateTime.Coder.Failure` (typealias)
- `IETF.RFC.5322.DateTime.Coder.Output` (typealias)
- `IETF.RFC.5322.DateTime.Components` (struct)
- `IETF.RFC.5322.DateTime.Components.Error` (enum)
- `IETF.RFC.5322.DateTime.Error` (enum)
- `IETF.RFC.5322.DateTime.LocalOffset` (enum)
- `IETF.RFC.5322.Domain` (struct)
- `IETF.RFC.5322.Domain.Error` (enum)
- `IETF.RFC.5322.DotAtom` (struct)
- `IETF.RFC.5322.Error` (enum)
- `IETF.RFC.5322.Group` (struct)
- `IETF.RFC.5322.Header` (struct)
- `IETF.RFC.5322.Header.Coder` (struct)
- `IETF.RFC.5322.Header.Coder.Failure` (typealias)
- `IETF.RFC.5322.Header.Coder.Output` (typealias)
- `IETF.RFC.5322.Header.Error` (enum)
- `IETF.RFC.5322.Header.Name` (struct)
- `IETF.RFC.5322.Header.Name.Coder` (struct)
- `IETF.RFC.5322.Header.Name.Coder.Failure` (typealias)
- `IETF.RFC.5322.Header.Name.Coder.Output` (typealias)
- `IETF.RFC.5322.Header.Name.Error` (enum)
- `IETF.RFC.5322.Header.Value` (struct)
- `IETF.RFC.5322.Header.Value.Coder` (struct)
- `IETF.RFC.5322.Header.Value.Coder.Failure` (typealias)
- `IETF.RFC.5322.Header.Value.Coder.Output` (typealias)
- `IETF.RFC.5322.Header.Value.Error` (enum)
- `IETF.RFC.5322.Headers` (struct)
- `IETF.RFC.5322.Mailbox` (struct)
- `IETF.RFC.5322.Mailbox.Coder` (struct)
- `IETF.RFC.5322.Mailbox.Coder.Failure` (typealias)
- `IETF.RFC.5322.Mailbox.Coder.Output` (typealias)
- `IETF.RFC.5322.Mailbox.Error` (enum)
- `IETF.RFC.5322.Mailbox.List` (struct)
- `IETF.RFC.5322.Mailbox.LocalPart` (struct)
- `IETF.RFC.5322.Mailbox.LocalPart.Coder` (struct)
- `IETF.RFC.5322.Mailbox.LocalPart.Coder.Failure` (typealias)
- `IETF.RFC.5322.Mailbox.LocalPart.Coder.Output` (typealias)
- `IETF.RFC.5322.Mailbox.LocalPart.Error` (enum)
- `IETF.RFC.5322.Message` (struct)
- `IETF.RFC.5322.Message.Bcc` (enum)
- `IETF.RFC.5322.Message.Block` (enum)
- `IETF.RFC.5322.Message.Destination` (struct)
- `IETF.RFC.5322.Message.Destination.Error` (enum)
- `IETF.RFC.5322.Message.Error` (enum)
- `IETF.RFC.5322.Message.ID` (struct)
- `IETF.RFC.5322.Message.ID.Coder` (struct)
- `IETF.RFC.5322.Message.ID.Coder.Failure` (typealias)
- `IETF.RFC.5322.Message.ID.Coder.Output` (typealias)
- `IETF.RFC.5322.Message.ID.Error` (enum)
- `IETF.RFC.5322.Message.ID.List` (struct)
- `IETF.RFC.5322.Message.Originator` (struct)
- `IETF.RFC.5322.Message.Originator.Error` (enum)
- `IETF.RFC.5322.Message.Path` (enum)
- `IETF.RFC.5322.Message.Raw` (struct)
- `IETF.RFC.5322.Message.Raw.Error` (enum)
- `IETF.RFC.5322.Message.Raw.Field` (struct)
- `IETF.RFC.5322.Message.Received` (struct)
- `IETF.RFC.5322.Message.Received.Token` (enum)
- `IETF.RFC.5322.Message.Reply` (struct)
- `IETF.RFC.5322.Message.Resent` (struct)
- `IETF.RFC.5322.Message.Trace` (struct)
- `IETF.RFC.5322.Message.Trace.Error` (enum)
- `IETF.RFC.5322.Phrase` (struct)
- `IETF.RFC.5322.Phrase.List` (struct)
- `IETF.RFC.5322.QuotedPair` (struct)
- `IETF.RFC.5322.QuotedString` (struct)
- `IETF.RFC.5322.Token` (enum)
- `IETF.RFC.5322.Token.Error` (enum)
- `IETF.RFC.5322.Whitespace` (enum)
- `IETF.RFC.5322.Whitespace.Coder` (struct)
- `IETF.RFC.5322.Whitespace.Coder.Failure` (typealias)
- `IETF.RFC.5322.Whitespace.Coder.Output` (typealias)
- `IETF.RFC.5322.Whitespace.Folding` (struct)
- `IETF.RFC.5322.Word` (enum)

### IETF_RFC_5322_Foundation_Integration

- `IETF.RFC.5322.DateTime.Format` (struct)

## Later documents

- Follows RFC 6854: Section 2 allows group syntax in From and Sender and their Resent forms; this package already reads and writes address lists there and refuses a Sender group with several mailboxes.

## Left out

- Sections 1.1 and 1.2.3: advice that code cannot carry out. They say what the document is about and how it is laid out, and ask nothing of a program.
- Section 1.2.1: advice that code cannot carry out. It says how a reader takes words such as MUST in the text.
- Section 1.2.2: in another package: rule-codes/ietf-rfc-5234, the notation in which this document writes its grammar
- Section 6: advice that code cannot carry out. It registers the names of the header fields with IANA. The fields themselves stand in section 3.6.
- Appendices A, A.1 and A.6: advice that code cannot carry out. A few sentences that introduce the examples below them, which are shown.
- Appendix B: advice that code cannot carry out. It lists what changed since RFC 822, RFC 1123 and RFC 2822. What it names stands in sections 2 to 4.
