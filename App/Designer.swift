import SwiftUI
import PhotosUI
import LinkPresentation

@main struct Designer: App {
    var body: some Scene { WindowGroup { Editor().preferredColorScheme(.dark) } }
}

struct SharePayload: Identifiable {
    let id = UUID()
    let items:[Any]
}
struct Share: UIViewControllerRepresentable {
    let payload:SharePayload
    func makeUIViewController(context:Context) -> UIActivityViewController {
        UIActivityViewController(activityItems:payload.items,applicationActivities:nil)
    }
    func updateUIViewController(_ controller:UIActivityViewController,context:Context) {}
}

struct Editor: View {
    @State private var input = ""
    @State private var title = ""
    @State private var summary = ""
    @State private var art:UIImage?
    @State private var picked:PhotosPickerItem?
    @State private var style = Style.ember
    @State private var message = "Paste a web address to get started."
    @State private var share:SharePayload?
    @State private var request = UUID()
    @State private var loading = false
    @State private var publishing = false
    @State private var confirm = false
    @AppStorage("owner") private var owner = ""
    @AppStorage("repo") private var repo = ""
    @State private var token = ""
    @AppStorage("published") private var published = ""
    @State private var ready = false
    @State private var status = ""
    var link:URL? { destination(input) }
    var headline:String { title.isEmpty ? link.map(fallback) ?? "Make the link yours." : title }
    var publisher:Publisher { Publisher(owner:owner,repo:repo,token:token) }
    var card:Card {
        Card(host:link?.host() ?? "cutthroat carnivore",headline:headline,summary:summary,art:art,style:style)
    }
    @MainActor func render() -> UIImage? {
        let renderer = ImageRenderer(content:card)
        renderer.scale = 1
        return renderer.uiImage
    }
    func invalidate() {
        request = UUID()
        loading = false
    }
    func reset() {
        invalidate()
        title = ""
        summary = ""
        art = nil
        picked = nil
        message = link == nil ? "Enter a web address." : "Using the address. Tap Fetch for website artwork."
    }
    @MainActor func fetch() async {
        guard let url = link else { return }
        invalidate()
        let current = request
        loading = true
        message = "Looking for a title and artwork…"
        defer { if current == request { loading = false } }
        do {
            let provider = LPMetadataProvider()
            provider.timeout = 12
            let metadata = try await provider.startFetchingMetadata(for:url)
            guard current == request else { return }
            if let name = metadata.title, !name.isEmpty { title = String(name.prefix(160)) }
            if let source = metadata.imageProvider, source.canLoadObject(ofClass:UIImage.self) {
                let picture:UIImage? = await withCheckedContinuation { continuation in
                    _ = source.loadObject(ofClass:UIImage.self) { object,_ in
                        continuation.resume(returning:object as? UIImage)
                    }
                }
                guard current == request else { return }
                art = picture?.preparingThumbnail(of:CGSize(width:1800,height:1800))
            }
            message = art == nil ? "No usable image. Choose a photo or keep the graphic." : "Check the title and crop before sharing."
        } catch {
            if current == request { message = "Couldn’t read this page. Edit the card manually." }
        }
    }
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment:.leading,spacing:18) {
                    Text("CC   /   CUTTHROAT CARNIVORE").font(.caption.monospaced().bold()).foregroundStyle(style.ink)
                    HStack {
                        TextField("example.com",text:Binding(get:{ input },set:{ input = $0; reset() })).keyboardType(.URL).textInputAutocapitalization(.never)
                            .autocorrectionDisabled().onSubmit { Task { await fetch() } }
                        PasteButton(payloadType:String.self) { values in
                            input = values.first ?? ""
                            reset()
                            Task { await fetch() }
                        }.labelStyle(.iconOnly)
                        Button("Fetch") { Task { await fetch() } }.disabled(link == nil || loading)
                    }
                    Text(message).font(.footnote).foregroundStyle(.secondary)
                    GeometryReader { geo in
                        card.scaleEffect(geo.size.width/1200,anchor:.topLeading)
                    }.aspectRatio(1200.0/630,contentMode:.fit).clipShape(RoundedRectangle(cornerRadius:16))
                    Picker("Palette",selection:$style) {
                        ForEach(Style.allCases,id:\.self) { Text($0.rawValue).tag($0) }
                    }.pickerStyle(.segmented)
                    TextField("Headline",text:Binding(get:{ title },set:{ invalidate(); title = String($0.prefix(160)) }),axis:.vertical).lineLimit(1...3)
                    TextField("Optional caption",text:Binding(get:{ summary },set:{ summary = String($0.prefix(240)) }),axis:.vertical).lineLimit(1...3)
                    HStack {
                        PhotosPicker(selection:$picked,matching:.images) { Label("Photo",systemImage:"photo") }
                        Button("Use graphic") { invalidate(); picked = nil; art = nil }
                    }.buttonStyle(.bordered)
                    HStack {
                        Button { if let image = render(), let link { share = SharePayload(items:[image,link]) } } label: {
                            Label("Image + link",systemImage:"square.and.arrow.up").frame(maxWidth:.infinity)
                        }.buttonStyle(.borderedProminent)
                        Button("Image only") { if let image = render() { share = SharePayload(items:[image]) } }.buttonStyle(.bordered)
                    }.disabled(link == nil || loading)
                    Button("Copy original URL") { UIPasteboard.general.url = link; message = "Original URL copied." }.disabled(link == nil)
                    Divider()
                    hosting
                }.padding(20).textFieldStyle(.roundedBorder)
            }.scrollDismissesKeyboard(.interactively)
            .navigationTitle("CC Link Designer").tint(style.ink)
            .sheet(item:$share) { Share(payload:$0) }
            .task(id:picked) {
                guard let picked else { return }
                invalidate()
                let current = request
                if let data = try? await picked.loadTransferable(type:Data.self), let photo = UIImage(data:data),
                   current == request, !Task.isCancelled {
                    art = photo.preparingThumbnail(of:CGSize(width:1800,height:1800))
                    message = "Using your photo."
                } else if current == request { message = "Couldn’t load that photo." }
            }
        }
    }

    var hosting:some View {
        VStack(alignment:.leading,spacing:14) {
            Text("Rich preview URL").font(.title2.bold())
            Text("Publish a separate page for apps that read Open Graph tags. Visitors tap through to the original site. Some apps hide previews or drop attachments.").font(.footnote).foregroundStyle(.secondary)
            DisclosureGroup("GitHub Pages setup") {
                VStack(alignment:.leading,spacing:10) {
                    Text("Use a dedicated public project repository with Pages set to main /docs. Enter a fine-grained token with Contents read and write for that repository only. The token stays in memory.").font(.footnote)
                    Link("Setup guide",destination:URL(string:"https://github.com/CutthroatCarnivore/CC-Link-Designer#hosting")!)
                    TextField("GitHub username",text:$owner)
                    TextField("Repository name",text:$repo)
                    SecureField("Fine-grained token",text:$token)
                    Button("Clear token") { token = "" }
                }.textInputAutocapitalization(.never).autocorrectionDisabled().padding(.top,10)
            }
            Button(publishing ? "Uploading…" : "Publish public card") { confirm = true }
                .buttonStyle(.borderedProminent).disabled(!publisher.valid || link == nil || loading || publishing)
                .alert("Publish to \(owner)/\(repo)?",isPresented:$confirm) {
                    Button("Publish",role:.destructive) { upload() }
                    Button("Cancel",role:.cancel) {}
                } message: { Text("Your image, text and full URL including query parameters will be public in Git history. Never publish private links.") }
            Text(status).font(.footnote)
            if let url = URL(string:published), !published.isEmpty {
                Text("Last upload • \(published)").font(.caption).textSelection(.enabled)
                HStack {
                    Button("Check live") { Task { await check(url) } }
                    if ready {
                        Button("Copy URL") { UIPasteboard.general.url = url; status = "Published URL copied." }
                        ShareLink(item:url)
                    }
                }.buttonStyle(.bordered)
            }
        }
    }
    @MainActor func check(_ url:URL) async {
        status = "Checking page and image…"
        let result = await Publisher.live(url)
        guard published == url.absoluteString else { return }
        ready = result
        status = result ? "Page and JPEG are live." : "Not live yet. Check Pages settings and try again in a few minutes."
    }
    @MainActor func upload() {
        guard let link, let bytes = render()?.jpegData(compressionQuality:0.91) else { return }
        let client = publisher, name = headline, caption = summary
        publishing = true
        status = "Uploading image and page…"
        Task {
            defer { publishing = false }
            do {
                let url = try await client.publish(url:link,title:name,summary:caption,image:bytes)
                ready = false
                published = url.absoluteString
                await check(url)
            } catch { status = error.localizedDescription }
        }
    }
}
