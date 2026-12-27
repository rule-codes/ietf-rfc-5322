#if canImport(Foundation)
    import Byte
    public import Foundation
    public import IETF_RFC_5322

    extension IETF.RFC.`5322`.DateTime {

        @frozen public struct Format {

            public let timezoneOffsetSeconds: Int64

            public init() {
                self.timezoneOffsetSeconds = 0
            }

            public init(timezoneOffsetSeconds: Int64) {
                self.timezoneOffsetSeconds = timezoneOffsetSeconds
            }
        }
    }

    extension IETF.RFC.`5322`.DateTime.Format {

        public func format(_ date: Foundation.Date) throws(IETF.RFC.`5322`.DateTime.Error) -> String {
            try IETF.RFC.`5322`.DateTime(foundationDate: date, timezoneOffsetSeconds: timezoneOffsetSeconds).description
        }

        public func parse(
            _ value: some StringProtocol
        ) throws(IETF.RFC.`5322`.DateTime.Error) -> Foundation.Date {
            try IETF.RFC.`5322`.DateTime(ascii: value.utf8.map(Byte.init(bitPattern:))).foundationDate
        }
    }

    extension Foundation.Date {

        public func formatted(
            _ style: IETF.RFC.`5322`.DateTime.Format
        ) throws(IETF.RFC.`5322`.DateTime.Error) -> String {
            try style.format(self)
        }

        public init(
            _ value: some StringProtocol,
            strategy: IETF.RFC.`5322`.DateTime.Format
        ) throws(IETF.RFC.`5322`.DateTime.Error) {
            let foundationDate = try strategy.parse(value)
            self = foundationDate
        }
    }

    extension IETF.RFC.`5322`.DateTime.Format {

        public static var rfc5322: IETF.RFC.`5322`.DateTime.Format {
            IETF.RFC.`5322`.DateTime.Format(timezoneOffsetSeconds: 0)
        }

        public static func rfc5322(timezoneOffsetSeconds: Int64) -> Self {
            Self(timezoneOffsetSeconds: timezoneOffsetSeconds)
        }
    }

    extension IETF.RFC.`5322`.DateTime {

        public var foundationDate: Foundation.Date {
            Foundation.Date(timeIntervalSince1970: TimeInterval(secondsSinceEpoch))
        }

        public init(
            foundationDate date: Foundation.Date,
            timezoneOffsetSeconds: Int64 = 0
        ) throws(IETF.RFC.`5322`.DateTime.Error) {
            guard let seconds = Int64(exactly: date.timeIntervalSince1970.rounded(.towardZero)) else {
                throw .overflow
            }
            self.init(secondsSinceEpoch: seconds, timezoneOffsetSeconds: timezoneOffsetSeconds)
        }
    }

    extension IETF.RFC.`5322`.DateTime {

        public func formatted<F: Foundation.FormatStyle>(_ style: F) -> F.FormatOutput
        where F.FormatInput == Foundation.Date {
            foundationDate.formatted(style)
        }
    }

    extension IETF.RFC.`5322`.DateTime {

        public func formatted(
            date: Foundation.Date.FormatStyle.DateStyle,
            time: Foundation.Date.FormatStyle.TimeStyle
        ) -> String {
            foundationDate.formatted(date: date, time: time)
        }
    }
#endif

#if (canImport(Foundation))
    extension IETF.RFC.`5322`.DateTime.Format: Swift.Equatable {}
#endif
#if (canImport(Foundation))
    extension IETF.RFC.`5322`.DateTime.Format: Swift.Hashable {}
#endif
