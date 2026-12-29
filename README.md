# CC Link Designer

A standalone iPhone app by Cutthroat Carnivore. Requires iOS 17 or later.

[Download the IPA](https://github.com/CutthroatCarnivore/CC-Link-Designer/releases/latest/download/CC-Link-Designer.ipa) · [Open the live sample](https://cutthroatcarnivore.github.io/CC-Link-Designer/sample.html)

![CC Link Designer example card](docs/sample.jpg)

## Install

The public IPA is unsigned. Sign and sideload it with your usual iOS signing tool, or open CCLinkDesigner.xcodeproj in Xcode, select your development team, choose a unique bundle ID and run on your iPhone.

## Design a card

1. Use the paste button to fetch a public HTTP or HTTPS page with Apple's LinkPresentation framework. You can also type an address and tap Fetch. Fetching contacts the destination and may contact its image hosts.
2. Check the headline and artwork. Missing metadata, sign-in walls and timeouts can leave a generated title based on the URL and a geometric background. Edit the title, enter a caption, pick a photo or use the graphic. Check for cropping and truncated text.
3. Choose Ember, Violet or Lagoon. Share the 1200 × 630 image with the original link or as an image alone. Some apps accept only one attachment. If needed, share the image first and paste the original URL into the caption.

The original site's tags stay unchanged. Receiving apps control whether they fetch, crop, cache or omit a preview. This app cannot guarantee a specific result across platforms.

## Hosting

Optional. For a single URL with custom Open Graph and large-image card metadata, use your own GitHub Pages **project** repository.

1. [Create a public repository](https://github.com/new) such as cc-cards with a README and a main branch. Use a dedicated repository without a custom domain.
2. Add an empty file named docs/.nojekyll on main. Under Settings → Pages, select Deploy from a branch, main, /docs and Save. Confirm the published address follows https://OWNER.github.io/REPO/.
3. Create a [fine-grained token](https://github.com/settings/personal-access-tokens/new) limited to that one repository. Grant Contents read and write. Use a short expiration. Never put a token into a card or commit it.
4. Expand GitHub Pages setup in the app. Enter the owner, exact repository name and token. The token stays in memory for the session. The app saves owner, repository and last published URL on the device.
5. Review the destination, then tap Publish public card. Two commits add a JPEG and HTML page to docs. The entire URL, including parameters, image and text become public in Git history. Avoid sensitive, invite-only and signed URLs. An interrupted upload may leave an image online.
6. Tap Check live after deployment. Copy the published URL or share it. Visitors see the card and tap through to the displayed destination. Changes require a new upload. Deleting both files from main removes the live page after deployment but does not erase history or cached copies.

## Build and verify

Use Xcode and XcodeGen on macOS. Run ./build.sh for the unsigned device IPA. The checked-in project can also be built directly with Xcode.

Run these from the repository root. The smoke test renders the sample and icon again.

    swiftc App/Card.swift App/Link.swift Tests/Smoke.swift -o /tmp/cc-smoke
    /tmp/cc-smoke
    swiftc App/Link.swift App/Publish.swift Tests/Check.swift -o /tmp/cc-check
    /tmp/cc-check https://cutthroatcarnivore.github.io/CC-Link-Designer/sample.html

Tests/PublishSmoke.swift is an optional live integration test. It accepts owner and repository as arguments and reads a token from standard input. Running it publishes a new public sample using two commits.
