import Foundation
import IETF_RFC_5322
import IETF_RFC_5322_Foundation_Integration
import Testing

@Suite
struct `IETF.RFC.5322.Headers+Codable Tests` {

    @Test
    func `headers decode to what was encoded`() throws {
        let headers: IETF.RFC.`5322`.Headers = [try IETF.RFC.`5322`.Header("Subject: one")]
        let data = try JSONEncoder().encode(headers)

        #expect(try JSONDecoder().decode(IETF.RFC.`5322`.Headers.self, from: data) == headers)
    }

    @Test
    func `the default format writes in UTC`() {
        let format = IETF.RFC.`5322`.DateTime.Format()

        #expect(format.timezoneOffsetSeconds == 0)
    }
}
