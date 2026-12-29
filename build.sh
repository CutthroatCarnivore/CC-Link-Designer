#!/bin/bash
set -euo pipefail
xcodegen generate
xcodebuild -project CCLinkDesigner.xcodeproj -scheme CCLinkDesigner -configuration Release -destination 'generic/platform=iOS' -derivedDataPath build/DerivedData CODE_SIGNING_ALLOWED=NO build
mkdir -p build/Payload
ditto build/DerivedData/Build/Products/Release-iphoneos/CCLinkDesigner.app build/Payload/CCLinkDesigner.app
cd build
ditto -c -k --keepParent Payload CC-Link-Designer.ipa
unzip -tq CC-Link-Designer.ipa
