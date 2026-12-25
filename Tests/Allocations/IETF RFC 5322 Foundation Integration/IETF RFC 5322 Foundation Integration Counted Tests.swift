#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Foundation
    import IETF_RFC_5322
    import IETF_RFC_5322_Foundation_Integration
    import Testing

    extension Allocations {
        // CEILING: The text is copied into an array of bytes, and the parts read from it are collected.
        @Test
        func `A date is parsed by the format`() {
            let text = "Fri, 21 Nov 1997 09:55:06 -0600"
            Self.record("IETF.RFC.`5322`.DateTime.Format.parse(_:)", expected: 15) {
                do { Benchmark.consume(try IETF.RFC.`5322`.DateTime.Format.rfc5322.parse(text)) } catch {}
            }
        }

        // CEILING: The text is copied into an array of bytes, and the parts read from it are collected.
        @Test
        func `A Foundation date is parsed from text`() {
            let text = "Fri, 21 Nov 1997 09:55:06 -0600"
            Self.record("Foundation.Date.init(_:strategy:)", expected: 15) {
                do { Benchmark.consume(try Foundation.Date(text, strategy: .rfc5322)) } catch {}
            }
        }
    }
#endif
