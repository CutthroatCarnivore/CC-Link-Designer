import Foundation

struct PublishError: LocalizedError {
    var errorDescription: String?
    init(_ message:String) { errorDescription = message }
}

struct Publisher {
    let owner:String
    let repo:String
    let token:String

    var valid:Bool {
        [owner,repo].allSatisfy { $0.range(of:"^[A-Za-z0-9][A-Za-z0-9._-]*$",options:.regularExpression) != nil } && !token.isEmpty
    }

    func publish(url:URL,title:String,summary:String,image:Data) async throws -> URL {
        guard valid else { throw PublishError("Enter your GitHub owner, repository and token.") }
        let id = UUID().uuidString.lowercased()
        let base = "https://\(owner.lowercased()).github.io/\(repo)/\(id)"
        let html = page(url:url,title:title,summary:summary,base:base)
        for (ext,bytes) in [("jpg",image),("html",Data(html.utf8))] {
            var req = URLRequest(url:URL(string:"https://api.github.com/repos/\(owner)/\(repo)/contents/docs/\(id).\(ext)")!)
            req.httpMethod = "PUT"
            req.setValue("Bearer "+token,forHTTPHeaderField:"Authorization")
            req.setValue("application/json",forHTTPHeaderField:"Content-Type")
            req.httpBody = try JSONSerialization.data(withJSONObject:["message":"Add CC card \(ext)","branch":"main","content":bytes.base64EncodedString()])
            let (_,response) = try await URLSession.shared.data(for:req)
            guard let status = (response as? HTTPURLResponse)?.statusCode, status == 201 else {
                throw PublishError("Upload failed for \(ext) (HTTP \((response as? HTTPURLResponse)?.statusCode ?? 0)). Check repository and Contents access. An earlier image upload may be public.")
            }
        }
        return URL(string:base+".html")!
    }

    static func live(_ url:URL) async -> Bool {
        do {
            for target in [url,url.deletingPathExtension().appendingPathExtension("jpg")] {
                var req = URLRequest(url:target,cachePolicy:.reloadIgnoringLocalCacheData,timeoutInterval:10)
                req.httpMethod = "HEAD"
                let (_,response) = try await URLSession.shared.data(for:req)
                guard (response as? HTTPURLResponse)?.statusCode == 200,
                      response.mimeType == (target.pathExtension == "jpg" ? "image/jpeg" : "text/html") else { return false }
            }
            return true
        } catch { return false }
    }
}
