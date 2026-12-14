import AppKit
import ServiceManagement

let teal = NSColor(name:nil) { $0.bestMatch(from:[.darkAqua,.aqua]) == .darkAqua ? NSColor(srgbRed:0.29,green:0.85,blue:0.75,alpha:1) : NSColor(srgbRed:0.01,green:0.44,blue:0.39,alpha:1) }
func fmt(_ n:Int)->String { n.formatted(.number.locale(Locale(identifier:"zh_CN"))) }
func stamp(_ date:Date, _ pattern:String)->String {
    let f = DateFormatter(); f.locale = Locale(identifier:"zh_CN"); f.dateFormat=pattern
    return f.string(from:date)
}
class Canvas:NSView { override var isFlipped:Bool { true } }
class Action:NSButton {
    var closure:()->Void = {}
    @objc func runAction(){ closure() }
}
class Panel:NSViewController {
    unowned let owner:Agent
    var settings=false, confirming=false, weekly=false
    var selected:Date?
    var note=""
    init(_ owner:Agent){self.owner=owner;super.init(nibName:nil,bundle:nil)}
    required init?(coder:NSCoder){fatalError()}
    override func loadView(){view=Canvas(frame:NSRect(x:0,y:0,width:360,height:483))}
    func label(_ text:String,_ x:CGFloat,_ y:CGFloat,_ w:CGFloat,_ size:CGFloat=13,_ weight:NSFont.Weight = .regular,_ color:NSColor = .labelColor,_ alignment:NSTextAlignment = .left){
        let v=NSTextField(labelWithString:text)
        v.font=NSFont.monospacedDigitSystemFont(ofSize:size,weight:weight)
        v.textColor=color; v.alignment=alignment; v.lineBreakMode = .byTruncatingTail
        v.frame=NSRect(x:x,y:y,width:w,height:ceil(size*1.48)+2)
        view.addSubview(v)
    }
    func bar(_ x:CGFloat,_ y:CGFloat,_ w:CGFloat,_ h:CGFloat,_ color:NSColor){
        let v=NSView(frame:NSRect(x:x,y:y,width:w,height:h));v.wantsLayer=true
        v.layer?.backgroundColor=color.cgColor;v.layer?.cornerRadius=min(4,h/2,w/2)
        view.addSubview(v)
    }
    func button(_ title:String,_ x:CGFloat,_ y:CGFloat,_ w:CGFloat,icon:String?=nil,enabled:Bool=true,_ run:@escaping ()->Void){
        let b=Action(frame:NSRect(x:x,y:y,width:w,height:28))
        b.title=title; b.isBordered=false;b.font = .systemFont(ofSize:13,weight:.medium)
        b.setButtonType(.momentaryChange); b.contentTintColor=teal
        if let icon { b.image=NSImage(systemSymbolName:icon,accessibilityDescription:title); b.imagePosition = .imageOnly; b.toolTip=title }
        b.isEnabled=enabled;b.target=b;b.action=#selector(Action.runAction);b.closure=run
        view.addSubview(b)
    }
    func drawPanel(){
        view.subviews.forEach{$0.removeFromSuperview()}
        view.effectiveAppearance.performAsCurrentDrawingAppearance {
            if settings { preferences() } else { dashboard() }
        }
    }
    func dashboard(){
        let s=owner.stats, now=Date(), d=selected ?? now, today=Stats.calendar.isDateInToday(d)
        let day=s.day(d), count=day.count
        let muted=NSColor.secondaryLabelColor
        button("前一天",12,12,28,icon:"chevron.left"){[unowned self] in selected=Stats.offset(-1,from:d);drawPanel()}
        button(today ? "今天 · "+stamp(d,"M 月 d 日") : stamp(d,"yyyy.MM.dd")+" · 回今天",40,12,148){[unowned self] in selected=nil;drawPanel()}
        button("后一天",188,12,28,icon:"chevron.right",enabled:!today){[unowned self] in selected=Stats.offset(1,from:d);drawPanel()}
        button(s.paused ? "继续统计":"暂停统计",230,12,76){[unowned self] in owner.pause()}
        button("设置",307,12,36,icon:"gearshape"){[unowned self] in settings=true;drawPanel()}
        label(fmt(count),19,48,195,38,.bold,teal)
        label("键盘敲击次数",21,98,158,12,.medium,muted)
        label("约 "+fmt(s.estimate(count))+" 字",174,64,165,18,.semibold,.labelColor,.right)
        label("按每字 "+String(format:"%.1f",s.ratio)+" 次估算",160,98,179,12,.regular,muted,.right)
        bar(22,130,316,1,.separatorColor)
        let data=weekly ? (-6...0).map{s.day(Stats.offset($0,from:d)).count} : day.hours
        let peak=data.max() ?? 0
        let peakIndex=data.firstIndex(of:peak) ?? 0
        let when=weekly ? stamp(Stats.offset(peakIndex-6,from:d),"M/d") : String(format:"%02d 时",peakIndex)
        label(peak==0 ? "暂无敲击记录" : "峰值  "+when+" · "+fmt(peak)+" 次",20,146,195,13,.semibold)
        button(weekly ? "按小时查看":"看近 7 天",235,141,110){[unowned self] in weekly.toggle();drawPanel()}
        let step=318/CGFloat(data.count)
        for (i,n) in data.enumerated(){
            let height=max(3,56*CGFloat(n)/CGFloat(max(1,peak)))
            let x=CGFloat(i)*step+21
            bar(x+2,232-height,step-4,height,n==0 ? .quaternaryLabelColor : teal.withAlphaComponent(n==peak ? 1:0.53))
            view.subviews.last?.toolTip=(weekly ? stamp(Stats.offset(i-6,from:d),"M/d") : "\(i) 时")+" · "+fmt(n)+" 次"
            if weekly { label(stamp(Stats.offset(i-6,from:d),"M/d"),x,237,step,11,.regular,muted,.center) }
            else if i%4==0 { label(String(format:"%02d",i),x-1,237,28,11,.regular,muted) }
        }
        label("应用分布",20,271,120,13,.semibold)
        label(s.byApp ? "按前台应用归类":"已关闭分类",170,271,169,11,.regular,muted,.right)
        var rows=day.apps.sorted{$0.value == $1.value ? $0.key < $1.key : $0.value > $1.value}.map{($0.key,$0.value)}
        let other=count-rows.prefix(3).reduce(0){$0+$1.1}
        if rows.count>4 || count>rows.reduce(0,{$0+$1.1}) {rows=Array(rows.prefix(3))+[("其他及未分类",other)]}
        if rows.isEmpty {label(today ? "在任意应用打字，几秒后就能看到统计。":"这一天没有记录。",20,324,320,13,.regular,muted,.center)}
        for (i,row) in rows.enumerated(){
            let y=CGFloat(i*23+298), share=CGFloat(row.1)/CGFloat(max(1,count))
            label(row.0,20,y,112,12)
            bar(139,y+6,103,6,.quaternaryLabelColor);bar(139,y+6,max(2,103*share),6,teal)
            label(fmt(row.1),242,y,57,12,.medium,.labelColor,.right)
            label(String(format:"%.0f%%",Double(share*100)),296,y,43,12,.regular,muted,.right)
        }
        bar(22,398,316,1,.separatorColor)
        label((today ? "本周  ":"当周  ")+fmt(s.total(.weekOfYear,at:d))+" 次",20,411,160,13,.medium)
        label((today ? "本月  ":"当月  ")+fmt(s.total(.month,at:d))+" 次",176,411,163,13,.medium,.labelColor,.right)
        label(owner.failed ? "保存失败，请检查磁盘空间" : s.paused ? "已暂停 · 不记录新敲击" : today ? "统计中 · 仅保存在这台 Mac" : "累计至所选日期 · 点击日期回今天",20,451,265,12,.regular,owner.failed ? .systemRed:muted)
        button("退出",288,445,58){NSApp.terminate(nil)}
    }
    func preferences(){
        let s=owner.stats
        button("返回",12,12,55){[unowned self] in settings=false;confirming=false;note="";drawPanel()}
        label("字迹 · 设置",90,16,180,15,.semibold,.labelColor,.center)
        label("每个字平均敲击",20,64,173,14,.medium)
        label(String(format:"%.1f 次",s.ratio),230,64,71,14,.semibold,teal,.center)
        for i in [-1,1] {
            button(i<0 ? "减少":"增加",i<0 ? 197:301,58,36,icon:i<0 ? "minus.circle":"plus.circle"){[unowned self] in
                owner.stats.ratio=max(1,min(10,(s.ratio*10+Double(i)).rounded()/10));owner.changed()
            }
        }
        let muted=NSColor.secondaryLabelColor
        label("用一段已知字数的文字校准：敲击增量 ÷ 字数。",20,95,325,12,.regular,muted)
        label("快捷键、删除等也会计入。调整比例会重算历史估值。",20,115,325,12,.regular,muted)
        bar(22,150,316,1,.separatorColor)
        func toggle(_ name:String,_ y:CGFloat,_ on:Bool,_ f:@escaping ()->Void){
            label(name,20,y+5,245,14)
            button(on ? "已开启":"已关闭",265,y,78,icon:on ? "checkmark.circle.fill":"circle",f)
        }
        toggle("菜单栏显示今日次数",166,s.showNumber){[unowned self] in owner.stats.showNumber.toggle();owner.changed()}
        toggle("按应用统计",207,s.byApp){[unowned self] in owner.sample();owner.stats.byApp.toggle();owner.refreshApp();owner.changed()}
        label("关闭后不再保存新的应用名称，已有分类会保留。",20,241,325,12,.regular,muted)
        let service=SMAppService.mainApp
        let pending=service.status == .requiresApproval
        toggle(pending ? "登录时启动（请到系统设置批准）":"登录时启动",270,service.status == .enabled){[unowned self] in
            if pending { SMAppService.openSystemSettingsLoginItems();return }
            do { if service.status == .enabled { try service.unregister() } else { try service.register() };note="" }
            catch {note="注册失败，请把应用移到「应用程序」后重试。"}
            drawPanel()
        }
        bar(22,315,316,1,.separatorColor)
        label("只读取系统累计次数，不读取按键内容。",20,336,325,13,.medium)
        label("数据保存在本机，不联网。暂停期间不累计。",20,360,325,12,.regular,muted)
        label(owner.failed ? "写入失败，请检查磁盘空间" : note,20,391,323,12,.regular,.systemOrange)
        if confirming {
            button("取消",17,431,68){[unowned self] in confirming=false;drawPanel()}
            button("确认永久清空全部记录",155,431,188){[unowned self] in confirming=false;owner.stats.days=[:];owner.baseline();owner.changed()}
        } else {
            button("清空历史记录",14,431,110){[unowned self] in confirming=true;drawPanel()}
            button("打开数据文件夹",200,431,145){[unowned self] in owner.save();NSWorkspace.shared.activateFileViewerSelecting([owner.store.file])}
        }
    }
}

final class Agent:NSObject,NSApplicationDelegate,NSPopoverDelegate {
    var stats=Stats(), meter=Meter(), current="其他"
    let store=FileStore(file:FileManager.default.urls(for:.applicationSupportDirectory,in:.userDomainMask)[0].appendingPathComponent("ZijiLocal/stats.json"))
    var item:NSStatusItem!
    lazy var pop:NSPopover = {
        let p=NSPopover()
        p.behavior = .transient
        p.contentViewController=panel
        p.delegate=self
        p.contentSize=NSSize(width:360,height:483)
        return p
    }()
    var visible=false
    lazy var panel=Panel(self)
    var dirty=false,failed=false,ready=false
    var blockers=Set<String>()
    var lastSave=Date(), dayKey=Stats.key(Date())
    var timer:Timer?
    func readCounter()->UInt32 { CGEventSource.counterForEventType(.combinedSessionState,eventType:.keyDown) }
    func baseline(){meter.last=readCounter()}
    func refreshApp(){
        current=stats.byApp ? (NSWorkspace.shared.frontmostApplication?.localizedName ?? "其他") : "未分类"
    }
    func applicationDidFinishLaunching(_ notification:Notification){
        #if TESTING
        startTest()
        return
        #else
        if let id=Bundle.main.bundleIdentifier, NSRunningApplication.runningApplications(withBundleIdentifier:id).count>1 { NSApp.terminate(nil);return }
        do { stats=try store.read() } catch {
            let alert=NSAlert();alert.messageText="无法读取字迹记录"
            alert.informativeText="为保护旧记录，字迹将退出。请检查 "+store.file.path
            alert.runModal();NSApp.terminate(nil);return
        }
        ready=true;setup();refreshApp();baseline()
        let nc=NSWorkspace.shared.notificationCenter
        nc.addObserver(forName:NSWorkspace.didActivateApplicationNotification,object:nil,queue:.main){[weak self] _ in self?.sample();self?.refreshApp()}
        for (off,on,k) in [(NSWorkspace.willSleepNotification,NSWorkspace.didWakeNotification,"sleep"),(NSWorkspace.sessionDidResignActiveNotification,NSWorkspace.sessionDidBecomeActiveNotification,"session"),(NSWorkspace.screensDidSleepNotification,NSWorkspace.screensDidWakeNotification,"display")]{
            nc.addObserver(forName:off,object:nil,queue:.main){[weak self] _ in self?.block(k,true)}
            nc.addObserver(forName:on,object:nil,queue:.main){[weak self] _ in self?.block(k,false)}
        }
        DistributedNotificationCenter.default().addObserver(self,selector:#selector(lock),name:NSNotification.Name("com.apple.screenIsLocked"),object:nil)
        DistributedNotificationCenter.default().addObserver(self,selector:#selector(unlock),name:NSNotification.Name("com.apple.screenIsUnlocked"),object:nil)
        if !FileManager.default.fileExists(atPath:store.file.path){save()}
        schedule()
        #endif
    }
    func setup(){
        item=NSStatusBar.system.statusItem(withLength:NSStatusItem.variableLength)
        item.button?.target=self;item.button?.action=#selector(openPanel)
        update()
    }
    func schedule(){
        timer?.invalidate()
        let interval:TimeInterval=stats.paused ? 60 : 3
        timer=Timer.scheduledTimer(withTimeInterval:interval,repeats:true){[weak self] _ in self?.sample()}
        timer?.tolerance=interval/5
    }
    @objc func lock(){block("lock",true)}
    @objc func unlock(){block("lock",false)}
    func block(_ key:String,_ value:Bool){
        if value { sample();blockers.insert(key);if dirty {save()} }
        else { blockers.remove(key);baseline();refreshApp() }
    }
    func pause(){sample();stats.paused.toggle();baseline();refreshApp();schedule();changed()}
    func changed(){save();update();if visible {panel.drawPanel()}}
    func sample(){
        let now=Date()
        let key=Stats.key(now)
        let n=stats.paused || !blockers.isEmpty ? 0 : meter.take(readCounter())
        if n>0 {stats.add(n,at:now,app:current);dirty=true}
        if dirty && abs(lastSave.timeIntervalSinceNow)>=30 {save()}
        if n>0 || key != dayKey {
            dayKey=key;update()
            if visible && !panel.settings {panel.drawPanel()}
        }
    }
    private var lastIcon=""
    func update(){
        let b=item.button, count=fmt(stats.day(Date()).count)
        let icon=failed ? "exclamationmark.triangle" : stats.paused ? "pause.circle":"keyboard"
        if lastIcon != icon {
            b?.image=NSImage(systemSymbolName:icon,accessibilityDescription:"字迹")
            b?.imagePosition = .imageLeading
            lastIcon=icon
        }
        b?.title=stats.showNumber ? " "+count : ""
        b?.toolTip=failed ? "字迹 · 保存失败" : stats.paused ? "字迹 · 已暂停":"字迹 · 今日 "+count+" 次"
    }
    func save(){
        #if !TESTING
        guard ready else{return}
        let prior=failed
        do{try store.save(stats);dirty=false;failed=false}catch{dirty=true;failed=true}
        lastSave=Date()
        if prior != failed {update();if visible {panel.drawPanel()}}
        #endif
    }
    @objc func openPanel(){
        if visible {pop.performClose(nil);return}
        sample();panel.drawPanel()
        if let b=item.button {visible=true;pop.show(relativeTo:b.bounds,of:b,preferredEdge:.minY);pop.contentViewController?.view.window?.makeKey()}
    }
    func popoverDidClose(_ notification:Notification){
        visible=false;panel.settings=false;panel.selected=nil;panel.confirming=false;panel.note=""
        if dirty {save()}
    }
    func applicationWillTerminate(_ notification:Notification){if ready {sample();save()}}
}
let app=NSApplication.shared
let agent=Agent()
app.setActivationPolicy(.accessory)
app.delegate=agent
app.run()
