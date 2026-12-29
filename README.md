# MasjidConnect

## Run
```
flutter pub get
flutter run
```
## Web (WhatsApp links browser mein)
```
flutter build web --release --dart-define=WEB_BASE_URL=https://yourdomain.com
```
`build/web` ko https://yourdomain.com par host karein. APK bhi isi `--dart-define` ke saath banayein.

## Live karne se pehle
- Domain: AndroidManifest.xml mein `masjidconnect.app` badlein.
- `web/.well-known/assetlinks.json` mein release key ka SHA256 daalein.
- iOS Universal Links ke liye Associated Domains aur `apple-app-site-association` chahiye (abhi sirf `masjidconnect://` scheme hai).
- Backend nahi hai: data app ki memory mein hai. Naye announcement / Jumma badlav doosre phone ya browser par nahi dikhenge.
- Payment gateway, login aur UPI ID demo hain.
- Reels: `lib/data.dart` mein `videoUrl` bharein.
