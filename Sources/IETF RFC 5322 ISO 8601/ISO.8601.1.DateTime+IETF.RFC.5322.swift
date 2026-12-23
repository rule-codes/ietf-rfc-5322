#if ISO_8601
    public import ISO_8601_1
    public import IETF_RFC_5322
    import Time

    extension ISO.`8601`.`1`.DateTime {

        public init(_ rfc5322: IETF.RFC.`5322`.DateTime) throws(ISO.`8601`.`1`.DateTime.Conversion.Error) {
            let instant = Time::Time.Instant(secondsSinceUnixEpoch: Int64(rfc5322.secondsSinceEpoch))
            let offset: ISO.`8601`.`1`.Timezone.Offset
            do throws(ISO.`8601`.`1`.Timezone.Offset.Error) {
                offset = try ISO.`8601`.`1`.Timezone.Offset(seconds: rfc5322.timezoneOffsetSeconds)
            } catch {
                throw .offset(error)
            }
            do throws(ISO.`8601`.`1`.DateTime.Error) {
                try self.init(instant, offset: offset)
            } catch {
                throw .dateTime(error)
            }
        }
    }

    extension IETF.RFC.`5322`.DateTime {

        public init(_ iso8601: ISO.`8601`.`1`.DateTime) {
            self.init(
                secondsSinceEpoch: Int(iso8601.instant.seconds),
                timezoneOffsetSeconds: iso8601.offset.seconds
            )
        }
    }
#endif
