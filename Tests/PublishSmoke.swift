import Foundation
@main struct PublishSmoke {
    static func main() async throws {
        guard CommandLine.arguments.count == 3, let token = readLine() else { return }
        let client = Publisher(owner:CommandLine.arguments[1],repo:CommandLine.arguments[2],token:token)
        let url = try await client.publish(url:destination("github.com/CutthroatCarnivore/CC-Link-Designer")!,title:"CC Link Designer",summary:"Turn any web link into a custom share card for iPhone.",image:Data(contentsOf:URL(fileURLWithPath:"docs/sample.jpg")))
        print(url.absoluteString)
    }
}
