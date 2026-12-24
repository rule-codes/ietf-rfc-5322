public import ASCII
import INCITS_4

extension IETF.RFC.`5322`.Mailbox {
    package enum Limits {}
}

extension IETF.RFC.`5322`.Mailbox.Limits {
    static let maxLength = 64
}

extension IETF.RFC.`5322` {

    public static let atextSymbols: Set<ASCII.Code> = [
        ASCII.Code.exclamationPoint,
        ASCII.Code.numberSign,
        ASCII.Code.dollarSign,
        ASCII.Code.percentSign,
        ASCII.Code.ampersand,
        ASCII.Code.apostrophe,
        ASCII.Code.asterisk,
        ASCII.Code.plusSign,
        ASCII.Code.hyphen,
        ASCII.Code.solidus,
        ASCII.Code.equalsSign,
        ASCII.Code.questionMark,
        ASCII.Code.circumflexAccent,
        ASCII.Code.underline,
        ASCII.Code.leftSingleQuotationMark,
        ASCII.Code.leftBrace,
        ASCII.Code.verticalLine,
        ASCII.Code.rightBrace,
        ASCII.Code.tilde,
    ]

    @inlinable
    public static func isSpecial(_ code: ASCII.Code) -> Bool {
        switch code.underlying {
        case 0x22, 0x28, 0x29, 0x2C, 0x2E, 0x3A...0x3C, 0x3E, 0x40, 0x5B...0x5D: true
        default: false
        }
    }

    public static func isAtext(_ code: ASCII.Code) -> Bool {
        code.isLetter || code.isDigit || atextSymbols.contains(code)
    }
}
