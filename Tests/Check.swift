import Foundation
@main struct Check {
    static func main() async throws {
        let url = URL(string:CommandLine.arguments[1])!
        let ok = await Publisher.live(url)
        precondition(ok)
        let (bytes,_) = try await URLSession.shared.data(from:url)
        let source = String(decoding:bytes,as:UTF8.self)
        let jpg = url.deletingPathExtension().appendingPathExtension("jpg")
        precondition(source.contains("property=\"og:image\" content=\"\(jpg.absoluteString)\""))
        precondition(source.contains("summary_large_image"))
        let (image,_) = try await URLSession.shared.data(from:jpg)
        let original = try Data(contentsOf:URL(fileURLWithPath:"docs/sample.jpg"))
        precondition(image == original)
        print("PASS public HTML, card tags and byte-identical JPEG")
    }
}
