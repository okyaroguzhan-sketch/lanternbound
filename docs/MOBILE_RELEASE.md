# Lanternbound — App Store & Google Play Yayın Rehberi

**Lanternbound (Fener Yolu)**, TypeScript + Three.js + Capacitor altyapısıyla geliştirilmiş, reklamsız ve Freemium (Bölüm I–III ücretsiz + `lanternbound_full_journey` tek seferlik tam sürüm kilidi) modeline hazır 6 bölümlük bir 2.5D mobil oyundur.

---

## 1. Yerelde Çalıştırma & Web Derleme

```bash
npm install
npm run dev      # Tarayıcı ve mobil ağda test (localhost:5173)
npm run build    # TypeScript kontrolü + production dist/ derlemesi
```

---

## 2. iOS (App Store) ve Android (Google Play) Paketleme

### İlk Kurulum
```bash
npm run build
npx cap add android
npx cap add ios
npx cap sync
```

### Android Studio ile Açma ve APK/AAB Alma
```bash
npm run build && npx cap sync android
npx cap open android
```
- **Google Play Console** için `Build > Generate Signed Bundle / APK > Android App Bundle (.aab)` adımlarını izleyin.
- `android/app/src/main/AndroidManifest.xml` içinde `android:screenOrientation="user"` veya tercih edilen yönlendirmeyi kontrol edin (oyun hem dikey hem yatay ekranı destekler).

### Xcode (macOS) ile Açma ve App Store'a Gönderme
```bash
npm run build && npx cap sync ios
npx cap open ios
```
- `Signing & Capabilities` altında Apple Developer Team ve Bundle ID (`com.lanternbound.game`) eşleştirin.
- **In-App Purchase** capability ekleyin.

---

## 3. Mağaza İçi Satın Alma (IAP) Bağlantısı

Projedeki `src/mobile/store.ts` dosyası `lanternbound_full_journey` **Non-Consumable (Tek Seferlik)** ürün kimliği için soyutlanmıştır.

Önerilen production eklentisi: **RevenueCat Capacitor SDK (`@revenuecat/purchases-capacitor`)** veya **`cordova-plugin-purchase`**.

1. App Store Connect ve Google Play Console'da `lanternbound_full_journey` adında **Non-Consumable** bir ürün oluşturun.
2. `@revenuecat/purchases-capacitor` kurup `StoreService.purchaseFullJourney()` ve `StoreService.restorePurchases()` metodlarını gerçek mağaza çağrılarına bağlayın.
3. Apple App Review kuralları gereği **"Satın Alımı Geri Yükle / Restore Purchase"** butonu oyun içinde halihazırda mevcuttur (`src/ui/hud.ts`).

---

## 4. App İkonu ve Açılış Ekranı (Splash Screen)

`@capacitor/assets` ile tek komutta tüm iOS ve Android boyutlarını üretebilirsiniz:
```bash
npx @capacitor/assets generate --iconBackgroundColor '#1a1612' --splashBackgroundColor '#1a1612'
```
(Kaynak görsel olarak `assets/icon-only.png` (1024×1024) ve `assets/splash.png` (2732×2732) eklemeniz yeterlidir.)
