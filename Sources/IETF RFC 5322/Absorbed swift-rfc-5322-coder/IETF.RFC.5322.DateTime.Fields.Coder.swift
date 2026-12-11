#if Coder
    import ASCII
    import Binary
    public import Byte
    public import Coder
    public import Cursor
    import Either
    import Pair
    import Parser
    import Serializer

    extension IETF.RFC.`5322`.DateTime.Fields {

        @frozen public struct Coder<Input: Cursor.`Protocol`<Byte, Never>, Buffer: RangeReplaceableCollection<Byte>>: Coding {

            public init() {}
        }
    }

    extension IETF.RFC.`5322`.DateTime.Fields.Coder {

        public typealias Failure = IETF.RFC.`5322`.DateTime.Fields.Error

        public borrowing func parse(_ input: inout Input) throws(Failure) -> IETF.RFC.`5322`.DateTime.Fields.Output {
            let start = input.checkpoint
            IETF.RFC.`5322`.Whitespace.Coder<Input, Buffer>().parse(&input)
            let probe = input.checkpoint
            let beginsWeekday = input.next().map(IETF.RFC.`5322`.DateTime.Fields.isLetter) ?? false
            input.seek(to: probe)
            let dayOfWeek: [Byte]?
            if beginsWeekday {
                do throws(IETF.RFC.`5322`.DateTime.Fields.DayOfWeek.Error) {
                    dayOfWeek = try IETF.RFC.`5322`.DateTime.Fields.DayOfWeek.Coder<Input, Buffer>().parse(&input)
                } catch { throw .expectedDate }
            } else {
                dayOfWeek = nil
            }
            let date: (Int, [Byte], Int)
            do throws(IETF.RFC.`5322`.DateTime.Fields.Date.Error) {
                date = try IETF.RFC.`5322`.DateTime.Fields.Date.Coder<Input, Buffer>().parse(&input)
            } catch {
                input.seek(to: start)
                throw .expectedDate
            }
            let time: (Int, Int, Int?)
            do throws(IETF.RFC.`5322`.DateTime.Fields.Time.Error) {
                time = try IETF.RFC.`5322`.DateTime.Fields.Time.Coder<Input, Buffer>().parse(&input)
            } catch {
                input.seek(to: start)
                throw .expectedTime
            }
            let zone: [Byte]
            do throws(IETF.RFC.`5322`.DateTime.Fields.Zone.Error) {
                zone = try IETF.RFC.`5322`.DateTime.Fields.Zone.Coder<Input, Buffer>().parse(&input)
            } catch {
                input.seek(to: start)
                throw .expectedZone
            }
            return (dayOfWeek, date.0, date.1, date.2, time.0, time.1, time.2, zone)
        }

        public borrowing func serialize(_ output: IETF.RFC.`5322`.DateTime.Fields.Output, into buffer: inout Buffer) throws(Failure) {
            if let dayOfWeek = output.dayOfWeek {
                do throws(IETF.RFC.`5322`.DateTime.Fields.DayOfWeek.Error) {
                    try IETF.RFC.`5322`.DateTime.Fields.DayOfWeek.Coder<Input, Buffer>().serialize(dayOfWeek, into: &buffer)
                } catch {
                    throw .expectedDate
                }
            }
            do throws(IETF.RFC.`5322`.DateTime.Fields.Date.Error) {
                try IETF.RFC.`5322`.DateTime.Fields.Date.Coder<Input, Buffer>().serialize((output.day, output.month, output.year), into: &buffer)
            } catch {
                throw .expectedDate
            }
            do throws(IETF.RFC.`5322`.DateTime.Fields.Time.Error) {
                try IETF.RFC.`5322`.DateTime.Fields.Time.Coder<Input, Buffer>().serialize((output.hour, output.minute, output.second), into: &buffer)
            } catch {
                throw .expectedTime
            }
            do throws(IETF.RFC.`5322`.DateTime.Fields.Zone.Error) {
                try IETF.RFC.`5322`.DateTime.Fields.Zone.Coder<Input, Buffer>().serialize(output.zone, into: &buffer)
            } catch {
                throw .expectedZone
            }
        }
    }
#endif
