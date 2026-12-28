# Eunora_iOS

Native SwiftUI app. Web synchronization details and remaining work are in
[docs/WEB_SYNC.md](docs/WEB_SYNC.md); build, test, screenshot, and performance
results are in [docs/QA_RESULTS.md](docs/QA_RESULTS.md).

## Local configuration

Before building, copy the configuration template:

```sh
cp configuration/service.example.json Eunora/Resources/service.json
```

Set `supabaseURL`, `anonKey` (the public publishable key), and `loginDomain`
for the intended environment. The app requires this file at launch. The local
`service.json` and Xcode user settings are ignored by Git. Never use a service
role key in the app bundle.

Open `Eunora.xcodeproj` in Xcode to build and run. The existing deployment
target is iOS 26.5.
