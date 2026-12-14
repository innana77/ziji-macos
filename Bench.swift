import AppKit
extension Agent {
    func startTest(){
        setup();baseline();schedule();refreshApp()
        let start=clock()
        DispatchQueue.main.asyncAfter(deadline:.now()+12){
            self.measure("idle",start,12)
            let now=Date()
            for i in 0..<7 {
                let d=Stats.offset(-i,from:now)
                for h in 0..<24 {
                    self.stats.add((h*337+200+i*45)%1100,at:Stats.calendar.date(bySettingHour:h,minute:0,second:0,of:d)!,app:["编辑器","浏览器","备忘录","其他"][h%4])
                }
            }
            self.openPanel()
            precondition(self.pop.isShown)
            self.panel.view.wantsLayer=true
            self.panel.view.layer?.backgroundColor=NSColor.windowBackgroundColor.cgColor
            self.capture("dashboard")
            self.panel.weekly=true; self.capture("week")
            self.panel.settings=true;self.capture("settings")
            self.panel.settings=false
            self.pop.close()
            self.visible=false
            let t=clock()
            var i=0
            _=Timer.scheduledTimer(withTimeInterval:3,repeats:true){ timer in
                self.stats.add(30,at:Date(),app:"编辑器");self.sample();self.update()
                i+=1
                if i==5 {
                    timer.invalidate()
                    self.measure("typing",t,15)
                    NSApp.terminate(nil)
                }
            }
        }
    }
    func measure(_ phase:String,_ start:clock_t,_ secs:Double){
        var info=mach_task_basic_info()
        var count=mach_msg_type_number_t(MemoryLayout.size(ofValue:info)/4)
        _=withUnsafeMutablePointer(to:&info){ptr in ptr.withMemoryRebound(to:integer_t.self,capacity:Int(count)){task_info(mach_task_self_,task_flavor_t(MACH_TASK_BASIC_INFO),$0,&count)}}
        var vm=task_vm_info_data_t()
        var vmcount=mach_msg_type_number_t(MemoryLayout.size(ofValue:vm)/4)
        _=withUnsafeMutablePointer(to:&vm){ptr in ptr.withMemoryRebound(to:integer_t.self,capacity:Int(vmcount)){task_info(mach_task_self_,task_flavor_t(TASK_VM_INFO),$0,&vmcount)}}
        print("footprint MB",Double(vm.phys_footprint)/1048576)
        print(phase,"CPU %",Double(clock()-start)/Double(CLOCKS_PER_SEC)/secs*100,"RSS MB",Double(info.resident_size)/1048576)
        fflush(stdout)
    }
    func capture(_ name:String){
        panel.drawPanel()
        let v=panel.view
        let bitmap=v.bitmapImageRepForCachingDisplay(in:v.bounds)!
        v.cacheDisplay(in:v.bounds,to:bitmap)
        try! bitmap.representation(using:.png,properties:[:])!.write(to:URL(fileURLWithPath:"work/"+name+".png"))
    }
}
