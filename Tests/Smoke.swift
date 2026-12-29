import SwiftUI
@main struct Smoke {
    @MainActor static func main() throws {
        precondition(destination("javascript:alert(1)") == nil)
        precondition(destination("https://me:password@example.com") == nil)
        precondition(fallback(destination("example.org/some-title")!) == "Some Title")
        let url = destination("github.com/CutthroatCarnivore/CC-Link-Designer")!
        let base = "https://cutthroatcarnivore.github.io/CC-Link-Designer/sample"
        let title = "CC Link Designer"
        let summary = "Turn any web link into a custom share card for iPhone."
        let html = page(url:url,title:title,summary:summary,base:base)
        precondition(html.contains(base+".jpg") && html.contains(url.absoluteString))
        precondition(escape("<script>\"&") == "&lt;script&gt;&quot;&amp;")
        try html.write(toFile:"docs/sample.html",atomically:true,encoding:.utf8)
        let card = Card(host:url.host()!,headline:title,summary:summary,art:nil,style:.ember)
        let image = ImageRenderer(content:card).cgImage!
        precondition(image.width == 1200 && image.height == 630)
        try NSBitmapImageRep(cgImage:image).representation(using:.jpeg,properties:[.compressionFactor:0.91])!.write(to:URL(fileURLWithPath:"docs/sample.jpg"))
        let icon = ZStack {
            LinearGradient(colors:[Color(red:1,green:0.36,blue:0.13),Color(red:0.85,green:0.04,blue:0.12)],startPoint:.topLeading,endPoint:.bottomTrailing)
            RoundedRectangle(cornerRadius:120).fill(.black).frame(width:840,height:570).rotationEffect(.degrees(-10))
            Text("CC").font(.system(size:450,weight:.black,design:.rounded)).italic().foregroundStyle(.white).rotationEffect(.degrees(-10))
        }.frame(width:1024,height:1024)
        let renderer = ImageRenderer(content:icon)
        renderer.isOpaque = true
        try NSBitmapImageRep(cgImage:renderer.cgImage!).representation(using:.png,properties:[:])!.write(to:URL(fileURLWithPath:"App/Assets.xcassets/AppIcon.appiconset/Icon.png"))
        print("PASS")
    }
}
