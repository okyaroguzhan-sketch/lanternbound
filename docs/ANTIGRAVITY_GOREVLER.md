# Lanternbound — Antigravity için İş Listesi

> Hazırlayan: Claude (27.11.2026). Kaynak: `godot/` klasöründeki kod, asset ve ses dosyalarının incelemesi + "How to make games with AI" rehberindeki ilkeler.
> Oyun çalıştırılarak **oynanmadı**. Web linki (Netlify) Claude'un tarayıcısında açılmadı. "His" ile ilgili maddeler, gerçek bir oyuncunun oynayıp onaylaması gereken tahminlerdir.

## Çalışma kuralları (her görevde geçerli)

1. **Her görevden sonra testleri çalıştır:** `godot/tests/e2e/run_e2e.ps1 -Tier all` ve `test_m1..m4`, `test_tier5_adversarial`. Kırmızı test bırakma. Yeni davranış için test ekle.
2. **Görsel stile dokunma.** Oyun tek bir resimsel (painterly) stilde. Yeni görsel eklenecekse aynı stilde, aynı ışık yönünde ve aynı kontur kalınlığında olmalı.
3. **Sahte asset üretme.** Bir ses veya görsel bulunamazsa kutu, sinüs sesi ya da placeholder koyma. `ASSET_NOTES.md` dosyasına "ne lazım, nereden alınır" notu yaz ve devam et.
4. Değişiklikleri küçük commit'lere böl. Her commit'te hangi görev numarasını kapattığını yaz.

---

## Asset kararı: Craftpix paketleri KULLANILMAYACAK

İncelenen paketler:
- `craftpix-net-724983-ocean-and-clouds-free-pixel-art-backgrounds` (8 deniz ve bulut arka planı, 2304×1296)
- `craftpix-net-926878-free-platformer-game-tileset-pixel-art` (32 px tileset, ağaçlar, mağara, ormanlık arka plan)

Neden kullanılmayacak:
- İkisi de **pixel art**. Oyunun karakterleri ve dünyası yüksek çözünürlüklü, resimsel illüstrasyon. Rehberdeki kural: "Farklı stildeki iki iyi asset bitmemiş bir oyun yapar. Piksel boyutu, gölgelendirme ve konturu eşleştir." Bu paketler eşleşmiyor. Tek bir katman olarak bile konsalar Defne ve Poyraz'ın yanında yabancı durur.
- Tileset'in teması (karanlık mağara, uçan adalar) Ege ve Anadolu temasıyla da uyuşmuyor.

Tek kullanım şekli: `Ocean_7` (kıyı kayalıkları ve deniz kemeri), Bölüm II (`turkuaz`) için yeni bir resimsel arka plan üretilecekse **kompozisyon referansı** olarak kullanılabilir. Build'e girmez.
Lisans notu: Craftpix free lisansı ticari kullanıma izin verir ama kaynak dosyaların yeniden dağıtılmasına izin vermez. Bu dosyaları repoya ve export'a koyma.

---

## P0 — Yayın öncesi şart

### Görev 1 — Müzik ve ortam seslerini gerçek parçalarla değiştir (EN ÖNEMLİ)
**Bulgu:** `assets/audio/music_title.wav`, `music_battle.wav` ve 6 adet `ambient_*.wav` dosyasının her biri **6,0 saniye, mono, 22 050 Hz**. Bunlar sentezlenmiş kısa döngüler. Görsel kalitenin yanında birkaç dakikada tekrara düşüp sinir bozuyor.
**Yapılacak:**
- Başlık, savaş ve her bölüm için **60–180 sn**, 44,1 kHz, stereo, **OGG Vorbis** döngüler koy. Döngü noktaları dikişsiz olsun. Sıcak, akustik ve Akdeniz hissi hedefle (bağlama, ud, gitar, hafif perküsyon).
- Kaynak önerileri: Kevin MacLeod (incompetech.com, CC BY 4.0, isim verilmeli). Ortam sesleri için CC0 kayıtlar (Freesound CC0 filtresi, Sonniss GDC paketleri): rüzgâr, dalga, cırcır böceği, martı, tren, fırtına.
- `autoload/audio_manager.gd` içindeki `amb_map` anahtarlarını koru, sadece dosya yollarını `.ogg` yap. `_load_wav` yerine `load()` ile `AudioStreamOggVorbis` kullan ve `loop = true` ayarla.
- Sahneler arası geçişte müzik **crossfade** olsun (0,6–1,0 sn).
- Başlık ekranına **Credits** ekranı ekle. CC BY parçaların sanatçı adı ve lisansı orada görünsün.
- İnternetten indiremiyorsan dosyaları sahte üretme. `ASSET_NOTES.md` dosyasına her parça için "aranacak tarz, süre, önerilen kaynak" listesini yaz.
**Kabul kriteri:** Hiçbir müzik veya ortam dosyası 45 sn'den kısa değil. Bölüm geçişinde ses kesilip patlamıyor. Credits ekranı var.

### Görev 2 — Web build'in açıldığını doğrula
**Bulgu:** `https://jazzy-bonbon-7a0d1a.netlify.app` adresinde sayfa kabuğu geliyor (başlık "Lanternbound"), ama Claude'un tarayıcısında sayfa yüklemesi başarısız oldu. Sebep doğrulanamadı.
**Yapılacak:**
- `export_presets.cfg` → Web: `variant/thread_support=false` zaten kapalı, yani COOP/COEP başlıkları gerekmemeli. Yine de Netlify'da `.wasm` için doğru MIME tipini (`application/wasm`) ve `.pck` sunumunu kontrol et. Gerekirse `web_build/_headers` dosyası ekle.
- Masaüstü Chrome, Safari ve mobil Safari/Chrome'da aç ve konsol hatalarını kaydet.
- Godot'nun varsayılan boot ekranı yerine oyuna uygun bir **yükleme ekranı** koy: logo, fener ikonu, ilerleme çubuğu. `index.png` ve boot splash rengini oyunun paletine çek.
**Kabul kriteri:** Link 4 tarayıcıda açılıyor ve 10 sn içinde başlık ekranına geliyor. Konsolda kırmızı hata yok.

### Görev 3 — İlk açılışta donmayı önle (GPU ısınması)
**Bulgu:** Tek bölümde bile 1–2 MB'lık 15–20 PNG var (panorama, zemin, orta plan, prop'lar). Rehberdeki uyarı: "Her şeyi ilk karede GPU'ya yüklemek sayfayı 3 sn dondurdu."
**Yapılacak:**
- Bölüm yüklenirken texture'ları yükleme ekranının arkasında **karelere bölerek** (kare başına 1–2 texture) önceden yükle ve bir kez çiz.
- Web ve mobil için büyük arka planlarda VRAM sıkıştırmasını (ETC2/ASTC) ve gerektiğinde çözünürlük düşürmeyi kontrol et.
**Kabul kriteri:** Bölüm başlarken ve ilk savaş açılırken 100 ms'yi aşan kare yok. Bunu bir test veya log ile ölç ve sonucu yaz.

### Görev 4 — Kontroller: Space ile zıplama ve gamepad desteği
**Bulgu:** `project.godot` input map'inde **sadece klavye** var. Joypad olayı yok. `jump` = W/↑, `interact` = **Space**/E. Web'de oyuncu Space'e basıp zıplamayı bekler.
**Yapılacak:**
- `jump`: W, ↑, **Space**, gamepad **A** (Bottom).
- `interact`: **E**, gamepad **X** (Left). Space'i interact'tan çıkar. HUD ve onboarding metinlerini de güncelle (`i18n.gd`).
- `whistle`: F, gamepad **Y** (Top).
- `move_*`: WASD, oklar, **D-pad** ve **sol analog** (deadzone 0,2).
- Pause: Esc / P / gamepad **Start**.
- Menülerde ve savaş butonlarında gamepad ile odak gezintisi olsun. Basılı tutulan yön **0,42 sn sonra, sonra her 0,12 sn'de** tekrarlasın.
- Kontrol ipuçları son kullanılan cihaza göre değişsin: klavye tuşu, gamepad ikonu veya dokunmatik. UI ve sesler her modda aynı kalsın.
**Kabul kriteri:** Oyunun tamamı (menü → prolog → Bölüm I sonu → savaş) sadece gamepad ile oynanabiliyor. e2e testine gamepad senaryosu eklendi.

---

## P1 — His ve okunabilirlik

### Görev 5 — Gerçek "vuruşta donma" (hit-stop)
**Bulgu:** `ui/battle_overlay.gd` içinde `_hit_stop()` var (satır ~1642), ama sadece `await create_timer(sec)` yapıyor. Sıralamayı bekletiyor, ama o sırada `_flash_and_recoil` tween'leri ve partiküller **çalışmaya devam ediyor**. Yani görsel donma yok.
**Yapılacak:** Hit-stop süresince düşman ve karakter aktörlerinin tween'lerini ve partiküllerini duraklat (`Tween.pause()` / `set_speed_scale(0)`), ya da kısa bir `Engine.time_scale` düşürmesi uygula (zamanlayıcıyı `ignore_time_scale` ile kur). Süreler mevcut haliyle kalsın: hafif vuruş 0,045 sn, ağır vuruş 0,065 sn. Aynı mantığı dünya içindeki tehlike çarpmalarına (`main.gd` `_on_hazard_hit`) da kısa süreli uygula.
**Kabul kriteri:** Hit-stop sırasında aktörlerin pozisyonu ve ölçeği sabit. Sonrasında recoil devam ediyor. Bunu test ile doğrula.

### Görev 6 — Karanlık bölümlerin okunabilirliği
**Bulgu:** Bölüm IV (`fenerburnu`, fırtına) ve Bölüm VI (`taskasaba`, gece festival) arka planları koyu. Rehberdeki kural: "Asla karanlık yapma. Gece bir renk kaymasıdır. Oyuncu göremezse korkmaz, sinirlenir."
**Yapılacak:**
- Zemin, platform, tehlike ve toplanabilir nesnelerin arka plandan net ayrıldığından emin ol: kenar ışığı, hafif dış parıltı veya arka planı biraz soldurma.
- Bir test ekle: her bölümde oyun alanından ekran görüntüsü al, oyuncu ve platform bölgesinin arka plana göre parlaklık kontrastını ölç ve logla.
**Kabul kriteri:** Telefonda, %50 ekran parlaklığında her platform ve tehlike seçilebiliyor. Bunu gerçek bir kişi onaylamalı.

### Görev 7 — "Kötü hissettiren" şeyleri ölç
Rehber: "Ölçmeden hissi düzeltemezsin. Bizim 'titrek çaprazlar' sorunumuz 118 karede 67 kamera titremesiydi."
- Kamera titremesini ölçen bir test ekle: kamera konumunun kare başı yön değiştirme sayısı. Özellikle balon (Bölüm III) ve sandal (Bölüm II) modlarında ölç.
- Zıplama verilerini dokümana yaz: SPEED 270, JUMP_VELOCITY −620, GRAVITY 1420, coyote 0,15 sn, buffer 0,15 sn. Değişiklik yapılırsa önce ve sonra değerleriyle kaydet.

### Görev 8 — Eski denetim raporunun durumunu güncelle
`godot/STUDIO_AUDIT_REPORT.md` eski görünüyor. İçindeki bazı maddeler çözülmüş durumda: Bölüm V–VI asset'leri, `AudioStreamGenerator`'ın kaldırılması, `TouchScreenButton`, `export_presets.cfg`, sahte IAP kilidinin kaldırılması.
**Yapılacak:** Her P0 ve P1 maddesi için mevcut kodda kontrol et, gerekiyorsa bir test yaz ve rapora **Durum: Çözüldü / Açık** sütunu ekle. Özellikle şunları kontrol et: Bölüm II tekrar girişte soft-lock, `digSpot` toplanabilirliği, balon boss'unun yüksek irtifada atlanması, final fenerleri yakılmadan bölümün bitebilmesi.

---

## P2 — Cila

- **Balon görseli:** `assets/ch3/hero_balloon.png` sepetindeki Defne ve Poyraz çok küçük. Kıyafetlerin (turuncu panço, kırmızı fular) ana karakterle aynı olduğunu kontrol et.
- **Önce türün en iyisini oyna:** Rehberin tavsiyesi. Tasarım kararları için *Ori*, *Gris* ve *A Short Hike* referans alınabilir. Bunu kod değil, insan yapmalı.
- **Paylaşım:** Gerçek oynanış videosuna "AI-generated" etiketi koyma. Rehbere göre insanlar oyunu sahte sanıyor.

---

## Teslim
İş bitince şunları teslim et: değişen dosyaların listesi, test sonuçlarının özeti (geçen/kalan), ölçüm logları (Görev 3, 6, 7) ve `ASSET_NOTES.md`.

---

## EK GÖREVLER (27.11.2026, sonradan eklendi)

### Görev 9 — Ücretsiz bölüm sayısını 2'ye indir
- Bölüm I–II ücretsiz, Bölüm III–VI tek seferlik satın almayla açılsın (SKU: `lanternbound_full_journey`, hedef fiyat 1,99 USD; Türkiye fiyatı Play Console'da elle ayarlanacak).
- Bölüm II sonundaki satın alma ekranı sıcak bir dille yazılsın, zorlayıcı olmasın. Akışın tamamı `HIKAYE_TASLAGI.md` §8'de.
- StoreKit (iOS) ve Play Billing (Android) gerçek ödemeyle test edilsin. "Satın alımı geri yükle" butonu olsun.
- **Kabul kriteri:** Satın almadan Bölüm III açılmıyor. Satın alma veya geri yükleme sonrası açılıyor. Debug test kancası release build'de çalışmıyor.

### Görev 10 — Oynanış süresi sayacı
- Her bölümün başlangıç ve bitiş süresini, ölüm sayısını ve savaş sürelerini yerel olarak kaydet. Gizli bir debug ekranında veya log dosyasında görünsün. Kapalı testte gerçek süre böyle ölçülecek.

### Görev 11 — Hikâye derinliği
- `HIKAYE_TASLAGI.md` dosyasındaki Dede'nin Mektupları, Anı Kutusu, ruh anıları, dil düzeltmeleri ve dinlenme noktaları uygulanacak.
- **Kabul kriteri:** 6 mektup TR ve EN olarak bölüm sonlarında görünüyor ve Dede'nin Defteri'nden tekrar okunabiliyor. Boss'lar yatıştırıldığında anı cümlesi çıkıyor. Görev metinlerinde "yen" ve "dağıt" kelimeleri kalmadı.

### Görev 12 — Bölümlere özgün oynanış
- `OYNANIS_TASARIMI.md` dosyasını uygula. Her bölüm kendi fiiline sahip olacak: I keşfet ve iz sür, II kürek çek ve suyu oku, III ısıt ve rüzgârı oku, IV sığın ve ışığı yönlendir, V dengede dur ve yardım et, VI ritmi hatırla ve ışığı yay.
- **Sıra:** Bölüm II → I → III → IV → V → VI. Her bölümden sonra testleri çalıştır ve dur, insan onayı bekle.
- **Kabul kriteri:** Her bölümün kendi kabul kriterleri `OYNANIS_TASARIMI.md` içinde. Deniz, gökyüzü, kule ve tren bölümlerinde `bramble` ve zıplanarak geçilen tehlike kalmadı.

---

## TEST SONRASI GÖREVLER (Claude testi, 27.11.2026, ayrıntılar `TEST_RAPORU.md` ve `test_shots/`)

### Görev 13 — Hatalar
- Ulaşılmamış ücretsiz bölüm ödeme ekranını açmasın, "önceki bölümü bitir" uyarısı göstersin (`main.gd` `_load_and_play`).
- Bölüm yüklenirken açık savaş ve hikâye ekranları kapansın (`_setup_chapter`).
- Ödeme ekranındaki fiyat ve "ücretsiz bölüm" metni koda sabit yazılmasın, mağazadan ve `chapters_data.gd`'den gelsin.
- **Kabul kriteri:** Her biri için bir e2e testi eklendi ve geçiyor.

### Görev 14 — Cila
- Varsayılan zorluk Story olsun.
- Başlık çizimi oyundaki Defne'ye uygun yeniden üretilsin (`ASSET_LISTESI.md` karakter tarifi).
- Zemin kesiti %15–20'ye insin ve bölüme göre değişsin.
- Bulutlar bölümün gökyüzü rengine göre boyansın.
- Karakter ölçeği ve kamera yakınlığı telefonda kontrol edilsin.
- Savaş butonları sadeleşsin (isim ve ikon, ayrıntı basılı tutunca).
- Tüm metinler `i18n.gd`'den gelsin.
- Klavye veya gamepad kullanılırken dokunmatik butonlar gizlensin.
- Web export boyutu küçültülsün (`TEST_RAPORU.md` madde 14).

**Önerilen sıra:** 13 → 9 → 14 → 11 → 12 (Bölüm II'den başlayarak).

### Görev 15 — Arayüzün yeniden tasarımı ("Bekçinin Defteri")
- `UI_TASARIMI.md` dosyasını uygula: tek Godot Theme, dokulu 9-slice butonlar ve paneller, fontlar, ikon seti (emoji yok), başlık ekranında logo ve asılı etiket menüsü, harita üzerinden bölüm seçimi, sade HUD, madalyonlu savaş ekranı, mektup şeklinde ödeme ekranı.
- UI çizimleri üretilene kadar sahte görsel koyma. Theme ve buton sahnesi yapısını önce kur, çizimler gelince bağla.
- **Kabul kriteri:** `UI_TASARIMI.md` §6'daki kriterler.

**Güncel önerilen sıra:** 13 → 9 → 14 → 15 → 11 → 12 (Bölüm II'den başlayarak).

### Görev 16 — Web'de dokunmatik çalışmıyor (kullanıcı bildirimi)
**Bulgu:** Kullanıcı Netlify'daki web sürümünü telefonda açtığında dokunmalar hiç algılanmadı. Claude, aynı projeyi Godot 4.7.2'de sanal ekranda gerçek `InputEventScreenTouch` olaylarıyla test etti: başlık butonu, sağ yön tuşu ve zıplama tuşu çalışıyor. Yani sorun büyük ihtimalle web katmanında ya da Netlify'daki sürümün eski olmasında.
**Yapılacak:**
1. Netlify'daki build'in güncel koddan alındığını doğrula. Build'e sürüm/tarih etiketi koy ve bunu başlık ekranının köşesinde küçükçe göster.
2. `web/custom_shell.html`: `#canvas` için de `touch-action: none` ekle. İlk `touchstart` ve `pointerdown` olayında `canvas.focus()` çağır. Tuvalin üstünde kalan bir HTML öğesi olmadığını kontrol et (`#status` kaldırılıyor mu?).
3. Gerçek telefonda test et: Android Chrome ve iOS Safari. Başlık butonları, yön tuşları ve aynı anda iki parmak (yürürken zıplama).
4. Aynı testi Android APK ile de yap. Web ve APK sonuçlarını `TEST_RAPORU.md`'ye yaz.
5. Geçici bir debug ayarı ekle: Ayarlar'da açılınca son dokunma olayını ve koordinatını ekranda göstersin (sadece debug build).
**Kabul kriteri:** Web ve APK'da, telefonda tüm dokunmatik kontroller çalışıyor. Sonuçlar cihaz adıyla rapora yazıldı.

**Güncel önerilen sıra:** 16 → 13 → 9 → 14 → 15 → 11 → 12
