# Lanternbound — Claude Test Raporu (27.11.2026, 8 görev tamamlandıktan sonra)

## Nasıl test edildi
- Proje kopyası Godot 4.7.2 (Linux) ile açıldı. Import hatasız.
- **e2e test paketi (tüm kademeler): 227 geçti, 1 kaldı.** Kalan test (`T4_SCEN_06`) `Oyunu_Baslat.bat` dosyasını arıyor. Bu dosya `godot/` klasörünün dışında olduğu için test kopyasına girmedi, gerçek bir hata değil.
- Oyun sanal bir ekranda (OpenGL, 1280×720) açıldı. Başlık, prolog ve 6 bölümün her biri basit bir botla 14 saniye oynatıldı ve ekran görüntüleri alındı: `test_shots/` klasörü.
- **Sınır:** Bot sadece sağa yürüyüp zıplıyor. Oynanış hissi, savaş dengesi ve ses değerlendirilmedi. Bunları gerçek oyuncu testinde ölç.
- Görev 9–12 (2 ücretsiz bölüm, sayaç, hikâye, bölüm mekanikleri) henüz uygulanmamış. Bu beklenen bir durum.

## Genel izlenim
Görsel kalite çok yüksek. Deniz, vadi ve tren arka planları özellikle güzel. Fırtına ve gece bölümleri karanlık olmasına rağmen okunabilir. Görev 6 işini yapmış.

## Bulgular

### Hatalar (Görev 13)
1. **Ulaşılmamış ücretsiz bölüm ödeme ekranını açıyor.** `main.gd` `_load_and_play()`: Bölüm henüz açılmamışsa (`is_chapter_unlocked == false`) ücretsiz olsa bile `hud.open_iap()` çağrılıyor. Oyuncu ödeme ekranında "Bölüm I–III ücretsiz" yazısını görüyor, ama bölüme giremiyor. Kafa karıştırıcı. **Düzeltme:** Kilit sebebi "önceki bölümü bitir" ise ödeme yerine kısa bir uyarı göster. Ödeme ekranı sadece `free == false` ve satın alınmamışsa açılsın. (`test_shots/07_odeme_ekrani_hatasi.png`)
2. **Bölüm değişince savaş ekranı açık kalıyor (olası).** Savaş açıkken başka bir bölüm yüklenince (`_load_and_play` → `_setup_chapter`) savaş ekranı kapanmıyor, önceki bölümün düşmanı yeni bölümde görünmeye devam ediyor. Test botu bunu doğrudan fonksiyon çağrısıyla tetikledi. Gerçek bir oyuncunun savaş sırasında Bölümler menüsüne ulaşıp ulaşamadığı kontrol edilmeli. **Düzeltme:** `_setup_chapter` başında savaş ve hikâye ekranlarını güvenli şekilde kapat.
3. **Ödeme ekranı metni eski.** "$4.99" ve "Chapters I–III are completely free" yazıyor. Karar: 1,99 USD ve 2 ücretsiz bölüm (Görev 9 ile birlikte güncellenecek). Fiyat metni koda sabit yazılmamalı, mağazadan gelen yerel fiyat gösterilmeli.

### Tasarım ve cila (Görev 14)
4. **Varsayılan zorluk "Challenge".** `game_state.gd` satır 28 ve 74. Huzurlu bir oyunda ilk açılış **Story** olmalı. Bot Bölüm I'de ilk diken çalısında "KO" olup bölüm başına döndü. Yeni oyuncu için çok sert.
5. **Başlık ekranındaki Defne farklı.** Başlık çiziminde Defne uzun örgülü saçlı ve şapkasız. Oyunda ve prologda kısa saçlı ve hasır şapkalı. Rehber kuralı: "Tek oyun, tek görünüş." Başlık çizimi oyundaki Defne'ye göre yeniden üretilmeli (`ASSET_LISTESI.md` karakter tarifi).
6. **Zemin kesiti ekranın üçte birini kaplıyor ve her bölümde aynı.** Ekranın alt %35'i toprak ve kök kesiti. Taş Kasaba'nın arnavut kaldırımının ve tren rayının altında bile aynı turuncu köklü toprak var. **Öneri:** Kamerayı biraz aşağı kaydırıp kesiti %15–20'ye indir. Kesit bölüme göre değişsin: kasabada taş temel, trende çakıl ve travers, kulede kaya.
7. **Fırtına ve gece gökyüzünde pembe bulutlar.** `shared/cloud_painted.png` gün batımı tonunda ve her bölümde aynı renkte kullanılıyor. Fırtınalı ve gece gökyüzünde sıcak pembe bulutlar yabancı duruyor. **Öneri:** Bulutlar bölümün gökyüzü rengine göre boyansın (fırtına: koyu gri-mavi, gece: lacivert ve ay ışığı kenarı).
8. **Karakterler küçük.** 720p'de Defne yaklaşık 70 px boyunda. Telefonda daha da küçük görünecek. Mevcut kamera zoom'u (1,15×, sadece dikey veya dar ekranlarda) yatay telefonlarda da uygulanmalı ya da 1,25×'e çıkarılmalı. Gerçek telefonda kontrol edilmeli.
9. **Tren bölümünde trende değilsin.** Defne rayların yanında yürüyor, tren sadece arka plandaki bir dekor. `OYNANIS_TASARIMI.md` Bölüm V ile çözülecek (Görev 12).
10. **Deniz bölümünün savaşı karada geçiyor.** Bölüm II'de savaş açılınca Defne ve Poyraz kuru bir zeminde duruyor. Savaş sahnesi bölümün ortamını kullanmalı (sandal ve su). Ya da `OYNANIS_TASARIMI.md`'deki gibi deniz boss'u dünya içinde çözülmeli.
11. **Savaş arayüzü fazla sayısal.** Butonlarda "16-20 Dawn Light · Breaks Shield · +1 Bond" gibi RPG sayıları var. Huzurlu bir oyun ve telefon ekranı için çok yoğun ve küçük. **Öneri:** Butonlarda sadece isim ve ikon. Ayrıntılar basılı tutunca açılsın. "Hasar" yerine "Işık", "yen" yerine "yatıştır" dili (`HIKAYE_TASLAGI.md` §7).
12. **Dil karışıklığı.** Arayüzde İngilizce ve Türkçe karışık görünebiliyor ("PET POYRAZ" gibi). Tüm sabit metinler `i18n.gd`'den gelmeli. Açılış dili cihaz diline göre seçilmeli.
13. **Masaüstünde dokunmatik butonlar görünüyor.** Klavye veya gamepad kullanılıyorsa ekrandaki yön butonları gizlenmeli (Görev 4'teki "son kullanılan cihaz" mantığıyla).

### Web build (Netlify)
14. **Web build Netlify'da açılmıyor (boyut).** Paket büyük çünkü PNG'lerin çoğu 1–2 MB ve kayıpsız. **Öneriler:** (a) Web export'u itch.io'ya HTML5 olarak yükle, (b) web için büyük arka planları kayıplı sıkıştırılmış (WebP veya kalite 80–85) ve gerektiğinde 0,75× çözünürlükle export et, (c) hikâye panolarını ilk açılışta değil, ihtiyaç anında yükle. Mobil sürümü etkilemez.

## Sonraki adım
Görev 13 (hatalar) → Görev 9 (2 ücretsiz bölüm ve fiyat) → Görev 14 (cila) → Görev 11 (hikâye) → Görev 12 (bölüm mekanikleri, önce Bölüm II).
