import SwiftUI
#if os(iOS)
typealias Bitmap = UIImage
#else
typealias Bitmap = NSImage
#endif

enum Style: String, CaseIterable {
    case ember = "Ember", ultraviolet = "Violet", lagoon = "Lagoon"
    var ink: Color {
        switch self {
        case .ember: Color(red:1, green:0.25, blue:0.14)
        case .ultraviolet: Color(red:0.72, green:0.43, blue:1)
        case .lagoon: Color(red:0.12, green:0.89, blue:0.77)
        }
    }
}

struct Card: View {
    var host: String
    var headline: String
    var summary: String
    var art: Bitmap?
    var style: Style
    var body: some View {
        ZStack(alignment: .leading) {
            Color(red:0.045, green:0.046, blue:0.07)
            RadialGradient(colors:[style.ink.opacity(0.62), .clear], center:.trailing, startRadius:0, endRadius:890)
            if let art {
                #if os(iOS)
                Image(uiImage:art).resizable().scaledToFill().frame(width:1200,height:630).clipped()
                #else
                Image(nsImage:art).resizable().scaledToFill().frame(width:1200,height:630).clipped()
                #endif
                LinearGradient(colors:[.black.opacity(0.95),.black.opacity(0.72),.black.opacity(0.13)], startPoint:.leading,endPoint:.trailing)
            } else {
                ForEach(0..<7) { i in
                    RoundedRectangle(cornerRadius:105)
                        .stroke(style.ink.opacity(0.85-Double(i)*0.1), lineWidth:15)
                        .frame(width:330+CGFloat(i*63),height:205+CGFloat(i*63))
                        .rotationEffect(.degrees(-42)).position(x:1080,y:265)
                }
            }
            VStack(alignment:.leading,spacing:20) {
                HStack(spacing:18) {
                    Text("CC").font(.system(size:34,weight:.black)).italic().foregroundStyle(.black)
                        .padding(.horizontal,16).padding(.vertical,7).background(style.ink,in:Capsule())
                    Text(host).font(.system(size:32,weight:.semibold,design:.monospaced)).lineLimit(1).minimumScaleFactor(0.55)
                }
                Spacer()
                Text(headline).font(.system(size:88,weight:.heavy,design:.rounded))
                    .lineLimit(3).minimumScaleFactor(0.49).frame(maxWidth:840,alignment:.leading)
                if !summary.isEmpty {
                    Text(summary).font(.system(size:35,weight:.medium)).lineLimit(2).frame(maxWidth:820,alignment:.leading)
                }
            }.foregroundStyle(.white).padding(64)
        }.frame(width:1200,height:630).clipped()
    }
}
