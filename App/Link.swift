import Foundation

func destination(_ input:String) -> URL? {
    var value = input.trimmingCharacters(in:.whitespacesAndNewlines)
    if !value.contains("://") { value = "https://" + value }
    guard let url = URL(string:value), ["http","https"].contains(url.scheme?.lowercased()),
          let host = url.host(), host.contains("."), !host.contains("%"), !host.contains(" "),
          url.user == nil, url.password == nil else { return nil }
    return url
}

func fallback(_ url:URL) -> String {
    let slug = url.deletingPathExtension().lastPathComponent
    if slug.isEmpty || slug == "/" { return url.host() ?? "Website" }
    return slug.replacingOccurrences(of:"-",with:" ").replacingOccurrences(of:"_",with:" ").capitalized
}

func escape(_ value:String) -> String {
    value.replacingOccurrences(of:"&",with:"&amp;").replacingOccurrences(of:"<",with:"&lt;")
        .replacingOccurrences(of:">",with:"&gt;").replacingOccurrences(of:"\"",with:"&quot;")
        .replacingOccurrences(of:"'",with:"&#39;")
}

func page(url:URL, title:String, summary:String, base:String) -> String {
    let name = escape(title), desc = escape(summary.isEmpty ? url.host()! : summary)
    return """
    <!doctype html><html lang="en"><head><meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>\(name)</title>
    <meta property="og:type" content="website">
    <meta property="og:title" content="\(name)">
    <meta property="og:description" content="\(desc)">
    <meta property="og:url" content="\(base).html">
    <meta property="og:image" content="\(base).jpg">
    <meta property="og:image:width" content="1200"><meta property="og:image:height" content="630">
    <meta property="og:image:alt" content="\(name)">
    <meta name="twitter:card" content="summary_large_image">
    <meta name="twitter:title" content="\(name)">
    <meta name="twitter:description" content="\(desc)">
    <meta name="twitter:image" content="\(base).jpg">
    <style>body{margin:0;background:#101015;color:white;font:18px system-ui;display:grid;place-items:center;min-height:100svh}main{width:min(92vw,780px);text-align:center;overflow-wrap:anywhere}img{width:100%;border-radius:22px}a{color:#fff}p a{display:inline-block;background:#ff563e;color:#100904;text-decoration:none;font-weight:750;padding:16px 26px;border-radius:36px}small{color:#aaa}</style>
    </head><body><main><a href="\(escape(url.absoluteString))" rel="noreferrer"><img src="\(base).jpg" alt="\(name)"></a>
    <p><a href="\(escape(url.absoluteString))" rel="noreferrer">Open \(escape(url.host()!)) ↗</a></p>
    <small>Shared via CC Link Designer</small></main></body></html>
    """
}
