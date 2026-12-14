import Foundation

struct Day: Codable {
    var hours = Array(repeating: 0, count: 24)
    var apps: [String: Int] = [:]
    var count: Int { hours.reduce(0,+) }
}
struct Stats: Codable {
    var days: [String: Day] = [:]
    var ratio = 3.5
    var byApp = true
    var paused = false
    var showNumber = true
    static var calendar: Calendar { var c = Calendar(identifier: .gregorian); c.timeZone = .current; c.firstWeekday = 2; return c }
    static func key(_ date: Date) -> String {
        let c = calendar.dateComponents([.year,.month,.day], from: date)
        return String(format:"%04d-%02d-%02d",c.year!,c.month!,c.day!)
    }
    static func offset(_ n:Int, from d:Date) -> Date { calendar.date(byAdding:.day,value:n,to:d)! }
    func day(_ d:Date) -> Day { days[Self.key(d)] ?? Day() }
    func total(_ component: Calendar.Component, at date:Date) -> Int {
        let start = Self.calendar.dateInterval(of:component,for:date)!.start
        let length = Self.calendar.dateComponents([.day],from:start,to:date).day ?? 0
        return (0...max(0,length)).reduce(0){$0 + day(Self.offset($1,from:start)).count}
    }
    func estimate(_ count:Int) -> Int { Int((Double(count)/ratio).rounded()) }
    mutating func add(_ n:Int, at date:Date, app:String) {
        guard n > 0, !paused else { return }
        let key = Self.key(date)
        days[key, default:Day()].hours[Self.calendar.component(.hour,from:date)] += n
        if byApp { days[key, default:Day()].apps[app,default:0] += n }
    }
}
struct Meter {
    var last:UInt32?
    mutating func take(_ current:UInt32) -> Int {
        defer { last = current }
        guard let last, current > last else { return 0 }
        let n = current-last
        return n <= 10000 ? Int(n) : 0
    }
}
struct FileStore {
    let file:URL
    func read() throws -> Stats {
        guard FileManager.default.fileExists(atPath:file.path) else { return Stats() }
        let s = try JSONDecoder().decode(Stats.self,from:Data(contentsOf:file))
        guard (1...10).contains(s.ratio), s.days.values.allSatisfy({$0.hours.count == 24 && $0.hours.allSatisfy{ (0...100000000).contains($0) }}) else { throw CocoaError(.fileReadCorruptFile) }
        return s
    }
    func save(_ stats:Stats) throws {
        try FileManager.default.createDirectory(at:file.deletingLastPathComponent(),withIntermediateDirectories:true,attributes:[.posixPermissions:0o700])
        try JSONEncoder().encode(stats).write(to:file,options:.atomic)
    }
}
