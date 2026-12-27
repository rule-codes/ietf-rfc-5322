# ietf-rfc-5322

Use this package when you need to read or write the parts of an email message as RFC 5322 defines them: mailboxes, header fields, the Date field, Message-IDs, or a whole message ready to send.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/ietf-rfc-5322", branch: "main")`
- `.product(name: "IETF RFC 5322", package: "ietf-rfc-5322")`
- `.product(name: "IETF RFC 5322 Foundation Integration", package: "ietf-rfc-5322")`
- `.product(name: "IETF RFC 5322 ISO 8601", package: "ietf-rfc-5322")`, which needs `traits: ["ISO_8601"]` on the `.package` line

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

## Left out

Another package's:

- Octets beyond ASCII, MIME and encoded words (2.1, 2.3): `ietf-rfc-2045`, `ietf-rfc-2046` and `ietf-rfc-2047`. A header field with such octets is a typed error when a message is read, and its bytes stay in the raw fields.
- Which domains exist and how mail reaches them (3.4.1): `ietf-rfc-1123` and `ietf-rfc-5321`.
- The clauses of `Received` (3.6.7): `ietf-rfc-5321`.
- Making a unique identifier (3.6.4): this package takes the unique part, and the program that sends makes it.
- Sending the separate copies for `Bcc` (3.6.3): the program that sends.

Advice that code cannot carry out, or only a recommendation:

- Showing long lines (2.1.1).
- Folding a field this package does not name, such as one another RFC defines, at its higher-level breaks (2.2.3): it is folded at white space.
- Giving the sender's local time, and which moment `Date` means (3.3, 3.6.1).
- Whether `From` names the true author, and when `Sender` is needless (3.6.2).
- When a changed message is a new message (3.6.4).
- When to resend and when to forward (3.6.6).
- Avoiding control characters in a body (3.5).
- Removing terminal escapes before display, and replies by blind recipients (5).

Obsolete, or left unspecified by the RFC:

- A meaning for a field other than `To`, `Cc` and `Bcc` that stands more than once (4.5): the first one is read, and each later one is kept as written among the additional headers. `Comments`, `Keywords`, trace and resent fields may repeat.
- The route of an obsolete address (4.4): it is read and not kept.

Not for an implementation:

- The registrations of section 6 and the history in Appendix B.
