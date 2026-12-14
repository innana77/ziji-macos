import Foundation
@main struct Tests {
    static func main() throws {
        var s = Stats(), m = Meter()
        let d = Stats.calendar.date(from:DateComponents(year:2026,month:12,day:14,hour:0))!
        assert(m.take(200)==0)
        s.add(m.take(210),at:d.addingTimeInterval(-1),app:"A")
        s.add(m.take(245),at:d,app:"B")
        assert(s.day(d).count==35 && s.day(d).apps["B"]==35 && s.estimate(35)==10)
        assert(s.day(Stats.offset(-1,from:d)).hours[23]==10)
        assert(s.total(.weekOfYear,at:d)==35 && s.total(.month,at:d)==45)
        assert(m.take(0)==0 && m.take(0)==0 && m.take(400000)==0)
        s.paused=true; s.add(200,at:d,app:"A"); s.paused=false
        s.byApp=false; s.add(5,at:d,app:"A")
        assert(s.day(d).count==40 && s.day(d).apps["A"]==nil)
        let store = FileStore(file: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString))
        try store.save(s)
        let copy = try store.read()
        assert(copy.day(d).count==40 && !copy.byApp)
        try FileManager.default.removeItem(at:store.file)
        print("PASS · baseline, rollover, reset, pause, app privacy, estimate, calendar, storage")
    }
}
