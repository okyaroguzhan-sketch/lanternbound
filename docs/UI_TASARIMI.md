# Lanternbound — Arayüz (UI) Tasarımı: "Bekçinin Defteri"

> Hazırlayan: Claude, 27.11.2026. Kaynak: `scripts/ui/*.gd` ve test ekran görüntüleri (`test_shots/`).
> Rehber kuralı: *"Arayüzü oyunun dünyasına uydur, kelimeleri resimlerle değiştir: ikonlar, kutucuklar, tuş resimleri."*

## 1. Şu anki durum: neden "yapay zekâ yapımı" gibi duruyor?

- Tüm arayüz kodla çiziliyor: `StyleBoxFlat` ile yarı saydam koyu dikdörtgenler, ince altın kenar, yuvarlatılmış köşeler (`hud_overlay.gd` 9 adet, `battle_overlay.gd` 7 adet). Hiçbir doku, çizim ya da malzeme yok. Bu, her yapay zekâ prototipinin varsayılan görünümü.
- Projede **hiç font dosyası yok**, Godot'nun varsayılan fontu kullanılıyor.
- İkonlar emoji (🔊, 📖, 🏮). Emoji her cihazda farklı görünür ve oyunun resimsel stiliyle hiç uyuşmaz.
- Başlık ekranında logo yok, sadece düz yazı. Butonlar ekranın ortasında yığılmış ve resmin üstünde yüzüyor.
- Savaş ekranı ve HUD, metin ve sayılarla dolu.

Oyunun dünyası el boyaması, sıcak ve dokulu. Arayüz ise düz ve dijital. İkisi arasındaki bu kopukluk "AI yapımı" hissini veriyor.

## 2. Tasarım fikri: Arayüz, Dede'nin eşyalarından yapılmış

Her arayüz parçası oyunun dünyasında var olan bir malzemeden yapılır:

| Malzeme | Nerede |
| :--- | :--- |
| **Eski kâğıt ve harita kâğıdı** (sararmış, kenarları hafif yırtık) | Paneller, mektuplar, görev notu, uyarılar |
| **Pirinç** (fenerin metali: perçin, menteşe, kakma) | Buton kenarları, çerçeve köşeleri, dokunmatik tuşlar |
| **Zeytin ağacı** (sıcak kahverengi ahşap) | Ana menü tabelaları, Bölümler haritasının çerçevesi |
| **Kilim deseni** (Defne'nin pançosu ve atkısından) | Panel kenar şeritleri, ayraçlar, yükleme çubuğu |
| **Kırmızı yün** (Poyraz'ın fuları) | Bağ göstergesi, seçili durum, kurdele işaretleri |
| **Mühür mumu** (kırmızı-kahverengi) | Önemli butonlar: "Yola Çık", satın alma |
| **Amber fener ışığı** | Vurgu, seçim parlaması, aktif durum |

**Renk paleti (UI için sabit):**
- Kâğıt: `#F1E3C6` · Koyu kâğıt: `#D9C29A` · Mürekkep: `#3B2A1E`
- Pirinç: `#B8863B` · Açık pirinç: `#E2B866` · Koyu pirinç: `#6E4B1F`
- Kilim kırmızısı: `#A33A2A` · Turkuaz: `#2F8C8C` · Zeytin: `#6B7B3A`
- Fener ışığı: `#FFC86B` (parlama, %40–60 saydamlık)

**Fontlar (OFL lisanslı, Türkçe karakterler test edilmeli: ğ ş ı İ ç ö ü):**
- **Başlıklar:** Karakterli, kitap havasında bir serif. Örneğin *Alegreya* veya *Fraunces*.
- **Metin:** Okunaklı, sıcak bir sans. Örneğin *Alegreya Sans* veya *Nunito*. Telefonda en az 16 px.
- **Mektuplar ve el notları:** El yazısı. Örneğin *Caveat*.
- Tüm fontlar `assets/fonts/` klasörüne lisans dosyalarıyla birlikte eklenmeli ve tek bir Godot `Theme` dosyasında tanımlanmalı.

## 3. Ekran ekran tasarım

### 3.1 Başlık ekranı (en önemli ekran)
**Şimdi:** Ortada düz yazı başlık, altında yüzen 5 buton ve küçük bir zorluk açıklaması.

**Yeni:**
- **Arka plan canlı olsun:** Mevcut veranda çizimi katmanlara ayrılsın. Fener hafifçe sallansın, ateş böcekleri uçsun, ağaçlar rüzgârda kıpırdasın, Poyraz kuyruk sallasın. Kamera çok yavaş kaysın.
- **Logo:** Elle çizilmiş "Lanternbound" yazısı, harflerden birinin yerinde küçük bir pirinç fener var, altında "Fener Yolu". Logo sol üstte, pirinç ve amber tonlarında. Düz yazı başlık tamamen kalkıyor.
- **Menü, verandanın direğine asılı kâğıt etiketler:** Sol tarafta, ipe bağlı 3–4 kâğıt etiket alt alta asılı, hafifçe sallanıyorlar:
  - **Yola Çık** (ilk etiket, kırmızı mühür mumuyla, en büyük)
  - **Dede'nin Haritası** (bölümler)
  - **Dede'nin Defteri** (günlük, mektuplar, anılar)
  - **Ayarlar** (dil, ses, zorluk, emeği geçenler)
- **Seçim efekti:** Parmak veya imleç bir etiketin üstüne gelince etiket hafifçe öne döner, arkasında fener ışığı parlar, kâğıt hışırtısı duyulur.
- **Zorluk seçimi başlık ekranından kalkıyor**, Ayarlar'a taşınıyor. İlk "Yola Çık"ta kısa bir soru soruluyor: "Nasıl bir yolculuk?" seçenekleri **Huzurlu** (varsayılan) ve **Meydan okuma**.
- Dil, ses gibi küçük ayarlar sağ üstte küçük pirinç ikonlar olarak duruyor, yazısız.

### 3.2 Dede'nin Haritası (bölüm seçimi)
**Şimdi:** Liste.
**Yeni:** Dede'nin elle çizdiği eski bir Anadolu haritası, ahşap masanın üstünde. 6 durak, kurşun kalemle çizilmiş noktalı bir yolla birbirine bağlı (Zeytinlik → Koy → Vadi → Fener Burnu → Tren → Taş Kasaba).
- **Bitmiş durak:** Küçük yanık bir fener simgesi ve yıldızlar (3 yıldızlı sistem varsa).
- **Sıradaki durak:** Fener yavaşça yanıp sönüyor.
- **Henüz ulaşılmamış:** Durak Unutuş Sisi ile kaplı. Dokununca "Önce önceki geçidi aydınlat" yazan küçük bir not çıkıyor (Görev 13'teki hatanın düzeltmesi buraya bağlanır).
- **Ücretli ve satın alınmamış:** Durak sisin arkasında görünüyor, üzerinde Dede'nin mühürlü zarfı var. Dokununca ödeme ekranı açılıyor.
- Haritada küçük bir Defne ve Poyraz figürü son kaldığın durakta duruyor.

### 3.3 Dede'nin Defteri (günlük)
Deri kaplı bir defter açılıyor. Sayfa çevirme animasyonu ve sesi var. Sekmeler, sayfa kenarına yapıştırılmış kâğıt kurdeleler: **Mektuplar**, **Anı Kutusu** (6 eşya, ahşap kutu bölmelerinde), **Anılar** (tekrar oynanabilir), **Ruhlar** (yatıştırılan ruhların küçük çizimleri ve tek cümlelik anıları).

### 3.4 Oyun içi HUD
**Şimdi:** Sol üstte koyu bir kutu: bölüm adı, iki çubuk, görev metni, KO sayacı. Sağ üstte 5 metin butonu.
**Yeni (çok daha az ve resimli):**
- **Fener göstergesi:** Çubuk yerine sol üstte küçük bir pirinç fener çizimi. İçindeki alev, ışık azaldıkça küçülür. Işık çok azalınca alev titrer.
- **Bağ göstergesi:** Fenerin yanında küçük bir Poyraz pati izi ve kırmızı fular. Bağ arttıkça fular dolar.
- **Kıvılcım sayacı:** Küçük bir kor ikonu ve sayı.
- **Görev:** Tek satır, iğneyle tutturulmuş küçük bir kâğıt notta, el yazısı fontla. 5 saniye sonra sararak küçülür, dokununca açılır.
- **KO sayacı kaldırılıyor** (huzurlu oyun hissine aykırı). Meydan okuma modunda sadece bölüm sonunda gösterilir.
- **Sağ üst:** Tek bir pirinç **duraklat** düğmesi. Bölümler, Defter, Dil ve Ses menüleri duraklatma ekranının içine taşınıyor.
- **Dokunmatik tuşlar:** Yuvarlak pirinç diskler, üzerlerine ok ve sembol kazınmış, %60 saydam. Basınca içeri göçüyor ve amber parlıyor. 4 sn dokunulmazsa %30'a soluyor. Klavye veya gamepad kullanılırken tamamen gizleniyor. Bölüme özgü fiil tuşu (kürek, brülör, denge) kendi ikonunu gösteriyor.
- **"Poyraz'ı sev" gibi bağlamsal butonlar:** Yazılı uzun bir hap buton yerine Poyraz'ın kafasının üstünde beliren küçük bir kalp veya pati balonu. Ona dokununca etkileşim oluyor.

### 3.5 Duraklatma ekranı
Ekran hafifçe bulanıklaşıp sepyaya döner. Ortada açık bir defter sayfası olur: **Devam**, **Dede'nin Haritası**, **Defter**, **Ayarlar**, **Başlığa Dön**. Her satır el yazısıyla yazılmış, solunda küçük bir mürekkep ikonu var.

### 3.6 Savaş ekranı
**Şimdi:** Büyük bir koyu panel, 4 metin butonu ve her birinde sayılar.
**Yeni:**
- Arena, bölümün kendi ortamında geçiyor (deniz bölümünde su, kulede taş).
- **Eylemler 3–4 büyük yuvarlak madalyon:** Pirinç kenarlı ve içi resimli (fener ışını, Poyraz'ın atılışı, kalkan, birlikte ışık). Sadece ikon ve kısa bir isim. Sayılar ve açıklama, madalyona **basılı tutunca** açılan küçük kâğıt notta.
- Düşmanın niyeti ("vurmaya hazırlanıyor") yazı yerine ruhun üzerinde beliren bir sembolle gösteriliyor.
- Işık ve ruh göstergeleri, HUD'daki fener ve ruhun etrafında sönen bir sis halkası olarak tasarlanıyor.

### 3.7 Bildirimler ve uyarılar
Ekranın üstünden kayan koyu kutular yerine küçük kâğıt şeritler, köşeden içeri kayıyor. El yazısı fontla yazılı, 2–3 saniye sonra rüzgârla uçup gidiyor. Önemli olanlarda (kontrol noktası, hatıra bulundu) küçük bir ikon var.

### 3.8 Ödeme ekranı
Satış ekranı değil, Dede'nin bir mektubu. Kâğıt bir zarf açılıyor. İçinde 3 satır: Dede'nin izinin devam ettiği yer, kalan bölümlerin küçük resimleri ve kırmızı mühür mumu şeklinde **"Yolculuğa Devam Et (fiyat)"** butonu. Altta küçük harflerle "Satın alımı geri yükle". Reklam dili yok.

## 4. Hareket ve ses (UI'ı canlandıran şey)

- **Her buton bir malzeme gibi davranıyor:** Kâğıt etiket sallanır, pirinç disk içeri göçer, ahşap tabela "tak" diye ses çıkarır.
- **Geçişler:** Menüler arası sayfa çevirme veya mürekkep yayılması (0,3–0,4 sn). Ani açılıp kapanma yok.
- **Seçim:** Gamepad veya klavyeyle gezinirken seçili öğenin arkasında küçük bir fener parlaması var (Görev 4'teki odak gezintisiyle uyumlu).
- **Sesler:** Kâğıt hışırtısı, pirinç tıkırtısı, ahşap vuruşu, mühür basma sesi. Her etkileşimin kendi sesi olmalı (Freesound CC0).
- **Abartma:** Animasyonlar küçük ve yavaş olmalı. Huzurlu oyun, sakin arayüz.

## 5. Gerekli UI çizimleri (üretim listesi)

Tümü **şeffaf PNG**. Butonlar ve paneller **9-slice** (dokuz parçalı) kullanılacak şekilde çizilmeli: kenarları ve köşeleri sabit, ortası uzayabilir. Ortak stil: `ASSET_LISTESI.md`'deki stil bloğu + *"game UI element, hand-painted, flat front view, centered, on plain background"*.

| ☐ | Dosya | İçerik |
| :-: | :--- | :--- |
| ☐ | `ui/logo_lanternbound.png` | El çizimi logo, "o" harfinin yerinde pirinç fener, altında "Fener Yolu" (yazıyı yapay zekâ bozabilir: logo yazısını bir görsel düzenleyicide font ile dizip sonra boyatmak daha güvenli) |
| ☐ | `ui/tag_paper.png` + `tag_paper_hover.png` | İpe asılı kâğıt etiket (9-slice), deliğinde ip ve pirinç halka |
| ☐ | `ui/tag_seal.png` | Kırmızı mühür mumlu ana etiket ("Yola Çık") |
| ☐ | `ui/panel_paper.png` | Sararmış kâğıt panel, kenarları hafif yırtık (9-slice) |
| ☐ | `ui/border_kilim.png` | Kilim desenli yatay şerit, sorunsuz tekrar eden |
| ☐ | `ui/brass_disc.png` + `brass_disc_pressed.png` | Yuvarlak pirinç dokunmatik tuş (boş, ikon ayrı) |
| ☐ | `ui/brass_corner.png` | Pirinç çerçeve köşesi (4 köşe için döndürülerek) |
| ☐ | `ui/medallion.png` | Savaş eylemi için büyük pirinç kenarlı madalyon (iç boş) |
| ☐ | `ui/hud_lantern_frame.png` + `hud_flame_*.png` | HUD fener göstergesi: çerçeve ve 4 alev boyutu |
| ☐ | `ui/note_pinned.png` | İğneyle tutturulmuş küçük görev notu |
| ☐ | `ui/slip_toast.png` | Bildirim için kâğıt şerit |
| ☐ | `ui/map_anatolia.png` | Dede'nin elle çizdiği Anadolu haritası (1376×768), 6 durak yeri boş |
| ☐ | `ui/map_fog.png` | Durakları örten sis bulutu (saydam) |
| ☐ | `ui/notebook_open.png` | Açık deri defter (iki sayfa), sekme kurdeleleri ayrı |
| ☐ | `ui/memory_box.png` | 6 bölmeli ahşap anı kutusu |
| ☐ | `ui/envelope_letter.png` + `wax_seal.png` | Ödeme ekranı zarfı ve mühür |
| ☐ | `ui/icons_sheet.png` | **İkon seti (tek sayfada, 24 adet, 128×128):** duraklat, ses açık/kapalı, dil, ayarlar, harita, defter, geri, ileri, kapat, kürek, brülör, sığın, denge, ezgi, ıslık/pati, zıplama, etkileşim, kalp, kıvılcım, yıldız, kilit, mektup, anı, gamepad. Hepsi aynı stilde: pirinç kazıma veya mürekkep çizimi, tek renk. |

**Önemli:** Emoji kullanımı tamamen kalkıyor. Bütün ikonlar bu setten gelecek.

## 6. Teknik uygulama (Antigravity için)

1. **Tek bir Godot Theme:** `assets/ui/lanternbound_theme.tres`. Button, Panel, Label, ProgressBar ve PopupPanel stilleri burada `StyleBoxTexture` (9-slice) ve fontlarla tanımlanır. Kodda `StyleBoxFlat.new()` ile stil üretilmez. `hud_overlay.gd`, `battle_overlay.gd` ve `storybook_overlay.gd` içindeki `_panel_style()` benzeri fonksiyonlar temaya bağlanır.
2. **Ortak buton sahnesi:** `scenes/ui/lb_button.tscn`. Varyantları: `tag` (kâğıt etiket), `disc` (pirinç disk), `seal` (mühür), `medallion`. Basma, üzerine gelme ve odak animasyonları ile sesleri bu sahnede bir kez tanımlanır, her yerde aynı davranır.
3. **Ekran sırası:** Başlık → HUD ve dokunmatik tuşlar → Duraklatma → Harita → Savaş → Defter → Ödeme → Bildirimler.
4. **Erişilebilirlik:** Minimum dokunma alanı 48×48 dp. Metin kontrastı kâğıt üzerinde koyu mürekkep olacak şekilde yeterli (en az 4.5:1). Ayarlarda yazı boyutu seçeneği (normal/büyük).
5. **Test:** Her ekranın 3 çözünürlükte ekran görüntüsü (1280×720, 2400×1080 telefon, 2048×1536 tablet) test klasörüne kaydedilsin. Çentikli (notch) ekranda hiçbir öğe kesilmemeli.

**Kabul kriteri:** Projede `StyleBoxFlat.new()` kullanılan arayüz kodu kalmadı (efektler hariç). Emoji ikon kalmadı. Başlık ekranında logo, asılı etiket menüsü ve canlı arka plan var. Bölüm seçimi harita üzerinden yapılıyor.
