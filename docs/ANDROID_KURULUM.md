# Lanternbound: Android'de İlk Deneme (Pazartesi Rehberi)

Hedef: oyunu kendi Android telefonuna kurup oynamak. Toplam süre yaklaşık 1–1,5 saat; çoğu indirme beklemesi.
Kayıt ya da ödeme yok; Play Console'a bu aşamada gerek yok.

---

## 1. Android Studio'yu kur (20–30 dk)

1. https://developer.android.com/studio adresinden Android Studio'yu indir ve kur. Kurulumda varsayılanlar yeterli.
2. İlk açılışta **Standard** kurulumu seç. Android SDK kendiliğinden iner.
3. Açılış ekranında **More Actions → SDK Manager**'a gir:
   - **SDK Platforms** sekmesinde **Android 15 (API 35)** işaretli olsun.
   - **SDK Tools** sekmesinde şunlar işaretli olsun: **Android SDK Build-Tools**, **Android SDK Command-line Tools (latest)**, **Android SDK Platform-Tools**.
   - **Apply** de, insin.
4. Üstteki **Android SDK Location** yolunu bir yere not et. Genelde şudur:
   `C:\Users\kmc13\AppData\Local\Android\Sdk`

Java'yı ayrıca kurmana gerek yok; Android Studio kendi Java'sıyla geliyor:
`C:\Program Files\Android\Android Studio\jbr`

## 2. Godot'yu Android'e bağla (5 dk)

1. Godot'yu aç: **Editor → Editor Settings → Export → Android**.
2. **Java SDK Path**: `C:\Program Files\Android\Android Studio\jbr`
3. **Android SDK Path**: 1. adımda not ettiğin yol.
4. **Debug Keystore** alanı boşsa sorun değil; Godot ilk dışa aktarmada test anahtarını kendisi oluşturur.

## 3. Android dışa aktarma şablonlarını indir (5–10 dk)

1. **Editor → Manage Export Templates → Download and Install**.
2. Godot sürümün 4.7.2 olmalı (projeyle aynı). İndirme ~1 GB.

## 4. İlk deneme için ayar (1 dk)

Projede Android ayarı Play Store'a göre hazırlandı (Gradle derlemesi açık). İlk telefon denemesi için bunu kapatmak daha az sorun çıkarır:

1. **Project → Export → Android** ön ayarını seç.
2. **Gradle Build → Use Gradle Build** kutusunu **kapat**.
3. **Package → Signed** açık kalsın (test anahtarıyla imzalar).

> Not: Satın alma eklentisi (Google Play Billing) eklendiğinde Gradle tekrar açılacak. O adımı ben hazırlayacağım.

## 5. Telefonu hazırla (5 dk)

1. Telefonda **Ayarlar → Telefon hakkında → Yapım numarası**'na 7 kez dokun. "Geliştirici oldunuz" mesajı çıkar.
2. **Ayarlar → Sistem → Geliştirici seçenekleri → USB hata ayıklama**'yı aç.
3. Telefonu USB kablosuyla bilgisayara bağla. Telefonda "USB hata ayıklamaya izin ver" sorusu çıkarsa **İzin ver**.

## 6. Kur ve oyna (2 dk)

**Yol A: tek tıkla (önerilen).** Godot'nun sağ üstünde, Oynat düğmelerinin yanında bir Android simgesi belirir. Ona tıkla; oyun derlenir, telefona kurulur ve açılır.

**Yol B: dosyayla.**
1. **Project → Export → Android → Export Project**, dosya adı `Lanternbound.apk`, **Export With Debug** işaretli.
2. APK'yı telefona kopyala (kablo, Drive ya da WhatsApp'la kendine gönder) ve dokunarak kur. "Bilinmeyen kaynaklar" izni isterse ver.

## 7. Telefonda neye bakalım?

Denerken şu notları alırsan sonraki düzeltmeleri hızla yaparım:

- Dokunmatik tuşlar rahat mı, parmak altında kalan yazı var mı?
- Akıcılık: Özellikle deniz ve festival bölümlerinde takılma var mı?
- Telefon ısınıyor mu, 15 dakikada pil ne kadar gidiyor?
- Yazılar okunuyor mu? (Ayarlar → Yazı Boyutu: Büyük seçeneği de var.)
- Titreşim hoş mu, fazla mı?
- Ses seviyeleri dengeli mi?

Ekran görüntüsü ya da kısa video atman yeterli.

---

## Sonra: Play Store yolu (özet)

1. Play Console hesabı aç (25 $, tek seferlik). Kimlik doğrulaması birkaç gün sürebilir; erken başla.
2. **Yükleme anahtarı** (upload keystore) oluştur. Bunu birlikte yapacağız. Bu dosyayı ve şifresini **kaybetme**; güncelleme yüklemek için şart.
3. Gradle açık, **AAB** formatında dışa aktarma.
4. Kapalı test: **en az 12 kişi, kesintisiz 14 gün**. Listeyi şimdiden topla (Gmail adresleri).
5. Mağaza metinleri `MAGAZA_METINLERI.md`'de, gizlilik politikası `web_build/privacy.html`'de hazır.

## Takılırsan

- **"Android SDK path is invalid"**: SDK yolunun sonunda `\Sdk` olduğundan emin ol.
- **"Could not find build-tools / apksigner"**: SDK Manager'dan **Build-Tools**'u kur (1. adım, 3. madde).
- **Android simgesi görünmüyor**: Telefonda USB hata ayıklama izni verilmemiş olabilir. Kabloyu çıkarıp tak, telefondaki soruyu onayla.
- **Kurulumda "Uygulama yüklenmedi"**: Telefonda eski bir sürüm varsa önce onu kaldır.

Hata mesajının ekran görüntüsünü at, birlikte çözeriz.
