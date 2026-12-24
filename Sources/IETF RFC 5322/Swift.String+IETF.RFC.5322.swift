extension String {

    var rfc5322FieldBodyInjectionReason: String? {
        for scalar in unicodeScalars {
            if scalar == "\r" || scalar == "\n" {
                return "must not contain a bare CR or LF (RFC 5322 header-injection guard)"
            }
            if scalar.isASCII, scalar != "\t", scalar.value < 0x20 || scalar.value == 0x7F {
                return "must not contain a control character other than HTAB (RFC 5322 3.2.5)"
            }
            if !scalar.isASCII {
                return "must be 7-bit ASCII (RFC 5322 header-injection guard)"
            }
        }
        return nil
    }
}
