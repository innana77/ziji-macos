import CoreGraphics
import ImageIO
import Foundation
let root=URL(fileURLWithPath:CommandLine.arguments[1])
for size in [16,32,128,256,512] {
    for scale in [1,2] {
        let n=size*scale
        let cs=CGColorSpaceCreateDeviceRGB()
        let g=CGContext(data:nil,width:n,height:n,bitsPerComponent:8,bytesPerRow:0,space:cs,bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)!
        g.scaleBy(x:CGFloat(n)/100,y:CGFloat(n)/100)
        func box(_ x:CGFloat,_ y:CGFloat,_ w:CGFloat,_ h:CGFloat,_ r:CGFloat){
            g.addPath(CGPath(roundedRect:CGRect(x:x,y:y,width:w,height:h),cornerWidth:r,cornerHeight:r,transform:nil))
        }
        box(9,9,82,82,19)
        g.clip()
        let colors=[CGColor(red:0.02,green:0.28,blue:0.28,alpha:1),CGColor(red:0.04,green:0.68,blue:0.56,alpha:1)]
        g.drawLinearGradient(CGGradient(colorsSpace:cs,colors:colors as CFArray,locations:nil)!,start:CGPoint(x:60,y:9),end:CGPoint(x:40,y:91),options:[.drawsBeforeStartLocation,.drawsAfterEndLocation])
        g.setFillColor(CGColor(gray:1,alpha:1))
        for (i,h) in [16,26,36,22].enumerated(){box(25+CGFloat(i)*14,40,9,CGFloat(h),3);g.fillPath()}
        box(25,26,51,7,3.5);g.fillPath()
        let url=root.appendingPathComponent("icon_\(size)x\(size)"+(scale==1 ? "":"@2x")+".png")
        let dest=CGImageDestinationCreateWithURL(url as CFURL,"public.png" as CFString,1,nil)!
        CGImageDestinationAddImage(dest,g.makeImage()!,nil)
        precondition(CGImageDestinationFinalize(dest))
    }
}
var records=Data()
func uint(_ n:Int)->Data {
    var v=UInt32(n).bigEndian
    return withUnsafeBytes(of:&v){Data($0)}
}
for (kind,id) in [("icp4","16x16"),("ic11","16x16@2x"),("icp5","32x32"),("ic12","32x32@2x"),("ic07","128x128"),("ic13","128x128@2x"),("ic08","256x256"),("ic14","256x256@2x"),("ic09","512x512"),("ic10","512x512@2x")] {
    let d=try Data(contentsOf:root.appendingPathComponent("icon_"+id+".png"))
    records.append(Data(kind.utf8));records.append(uint(d.count+8));records.append(d)
}
try (Data("icns".utf8)+uint(records.count+8)+records).write(to:URL(fileURLWithPath:CommandLine.arguments[2]))
