# Lanternbound — Yeni Asset Listesi ve Üretim Rehberi

> Hazırlayan: Claude, 27.11.2026. Kaynak: `HIKAYE_TASLAGI.md`, `OYNANIS_TASARIMI.md` ve mevcut `godot/assets/` klasörü.
> Durum sütunlarını üretildikçe işaretle: ☐ → ☑

## 0. Altın kurallar

1. **Hazır asset paketi yok.** Her şey mevcut resimsel stille üretilecek.
2. **Her isteğe referans görsel ekle.** Karakterler için `assets/ch1/defne_hero.png` ve `assets/ch1/poyraz_hero.png`, sahneler için `assets/story/prologue_1_bedside.png`.
3. **Önce 1 tane üret, mevcutlarla yan yana koy, sonra devam et.** Stil tutmuyorsa istemi düzelt, toplu üretime geçme.
4. **Boyutlar mevcut dosyalarla aynı:** karakter ~460–640 px yükseklik, hikâye panosu 1376×768, rig parçaları en fazla 512 px.
5. **Şeffaf arka plan:** Sprite'lar şeffaf PNG olmalı. Araç şeffaf vermiyorsa düz yeşil (#00FF00) arka planla üret, sonra arka planı temizle (Adobe arka plan silme veya benzeri).

### Ortak stil bloğu (her istemin sonuna)
> Painterly storybook illustration, warm hand-painted textures, soft lantern glow, Mediterranean/Anatolian setting, cozy and calm mood, gentle rim light, rich warm palette (olive green, terracotta, amber, turquoise), clean readable silhouette, no text, no logos, matching the reference images exactly.

### Karakter tarifleri (aynen kopyala)
- **Defne:** 9-year-old girl, short brown hair, straw hat, orange patterned poncho, dark red scarf, crossbody leather satchel, brown boots, holding a brass lantern with an amber glow.
- **Poyraz:** medium-sized cream/golden dog with a curled tail and a red neck scarf.
- **Dede (yaşlı):** 75-year-old man, short white beard, grey wool flat cap, dark vest over a cream shirt, thick wooden cane, slightly bent back, warm kind eyes.
- **Çocuk Dede:** 9-year-old boy, short dark hair, patched brown shorts, cream shirt with rolled sleeves, grey wool flat cap too big for him, barefoot or simple sandals.
- **Tarçın:** medium-sized cinnamon/golden dog, very similar to Poyraz but slightly darker, with a red ribbon tied on its collar.

---

## 1. "Düz PNG" mi, canlı görüntü mü?

**Cevap: PNG olarak üretilecek, ama tek parça değil katmanlı.** Canlılık çizimin kendisinden değil, Godot'da katmanların ve basit efektlerin birlikte kullanılmasından gelecek. Mevcut oyunda bunun temeli zaten var: arka plan, orta plan ve ön plan katmanları (`bg_*`, `mid_*`, `fg_foliage`), Defne'nin parçalı rig'i, Poyraz'ın UV bükme shader'ı, uçuşan partiküller ve fener ışığı (`PointLight2D`).

Kullanılacak teknikler (hepsi Godot 4 GL Compatibility'de, telefonda çalışır):

| Teknik | Ne yapar | Nerede |
| :--- | :--- | :--- |
| **Katmanlı pano (2.5D parallax)** | Hikâye panosu 3–4 ayrı PNG katman: gökyüzü, uzak plan, karakterler, ön plan. Katmanlar farklı hızda 10–30 px kayar, çok yavaş yaklaşma eklenir. Durağan bir resim yerine kamera hareket ediyormuş gibi derinlik hissi verir. | Tüm hikâye panoları, mektup arka planları |
| **Rüzgâr sallanma shader'ı** | Görselin üst kısmını alt kısmına göre hafifçe sinüsle kaydırır. Ağaç, ot, bayrak, atkı, perde rüzgârda sallanır. | Zeytin ağaçları, otlar, bayraklar, Defne'nin atkısı, çamaşırlar |
| **Nefes ve bekleme animasyonu** | Tween ile %1–2 dikey ölçek ve 1–2 px yukarı-aşağı hareket. | Tüm yan karakterler (yolcular, kasabalılar, bendirci) |
| **2D normal map ve fener ışığı** | Her önemli sprite için bir normal map üretilir. Fener ışığı yaklaşınca nesne kenarlarından gerçekten aydınlanır, hacimli görünür. Normal map'ler ücretsiz bir araçla (örneğin Laigter) PNG'den otomatik üretilebilir. | Kule içi, tünel, gece kasabası, Defne ve Poyraz |
| **Su shader'ı** | Dalga hareketi, yakamoz parıltısı ve sandalın suda hafif yansıması. Fizikteki dalga fonksiyonuyla (`sea_height`) aynı değeri kullanmalı. | Bölüm II |
| **Sis ve ışık huzmesi katmanları** | Yarı saydam, yavaşça kayan sis şeritleri ve additive (toplamsal) ışık huzmeleri. | Sabah zeytinliği, vadi, tünel, kasaba |
| **Partiküller** | Kıvılcım, toz, yaprak, ateş böceği, köpük, kar taneleri. | Her bölüm (mevcut sistem genişletilecek) |
| **Flipbook efektleri** | Yapay zekâ video aracında siyah arka planda tek başına çekilen efekt karelere bölünür (8–16 kare) ve additive olarak katmanlanır. | Brülör alevi, kürek sıçraması, mürekkep yayılması |

**Performans sınırı:** Ekranda aynı anda en fazla 3–4 `PointLight2D` ve 2 tam ekran yarı saydam katman kullan. Her yeni efekti düşük seviye bir Android telefonda test et.

---

## 2. Hikâye panoları (katmanlı)

Her pano **4 katman** olarak üretilecek (aynı 1376×768 tuval, şeffaf PNG):
`_L0_sky` (gökyüzü/uzak) · `_L1_far` (uzak plan) · `_L2_main` (karakterler ve ana nesne) · `_L3_fore` (ön plan yaprak, çerçeve, sis)

**Üretim yöntemi:** Önce panoyu tek parça olarak üret. Sonra aynı görseli referans vererek her katmanı ayrı ürettir ("only the background sky and distant hills, everything else transparent" gibi), ya da tek parçayı bir görsel düzenleyicide katmanlara ayır. Arkada kalan boşlukları doldurmak için Adobe'nin üretken doldurma/genişletme aracı kullanılabilir.

| ☐ | Dosya | İçerik ve istem | Canlılık |
| :-: | :--- | :--- | :--- |
| ☐ | `story/prologue_2b_note` | Close-up of an empty wooden bed in a stone cottage at early dawn, a folded handwritten note on a knitted pillow, an empty cane hook on the wall, soft blue morning light through a small window, Poyraz sniffing the bed edge, Defne's small hand reaching for the note in the foreground. | Perde sallanır, toz zerrecikleri ışıkta süzülür, yavaş yaklaşma |
| ☐ | `story/trail_ch1_campfire` | A small campfire still smoking under an old olive tree at morning, a dented tin tea cup and a cane mark in the soil, Defne crouching to touch the warm ashes, Poyraz sniffing the cup. | Duman flipbook'u, zeytin yaprakları sallanır |
| ☐ | `story/trail_ch2_boat` | A small wooden rowing boat tied to a weathered pier, wet oars, a grey wool thread caught on the oarlock, turquoise water, Defne and Poyraz looking at it. | Su shader'ı, halat hafifçe sallanır, martı geçer |
| ☐ | `story/story_ch2_glimpse` | Sunset over a turquoise Aegean cove; far on the opposite shore a tiny silhouette of an old man with a cane and a glowing lantern stepping into a striped hot-air balloon basket; Defne at the end of a wooden pier in the foreground waving, Poyraz barking beside her; long golden shadows. | Balon katmanı yavaşça yükselir, Dede'nin feneri iki kez parlar, su ışıltısı. **En önemli pano.** |
| ☐ | `story/trail_ch3_tea` | Next to a Cappadocian fairy chimney at dawn, a neatly folded wool blanket and a small tulip-shaped tea glass still steaming on a flat rock, Defne sitting, Poyraz lying beside her, balloons far in the sky. | Çay buharı, uzak balonlar süzülür |
| ☐ | `story/trail_ch4_stairs` | Inside a stone lighthouse spiral staircase lit by a lantern, a small lantern drawn in chalk on the wall, a cane resting mark on one step, rain on a small window. | Yağmur damlaları, fener ışığı normal map ile duvarda gezinir |
| ☐ | `story/trail_ch5_ticket` | Inside a warm mahogany train carriage, an old kind conductor holding out half of a torn old paper ticket to Defne, Poyraz wagging, steppe landscape through the window. | Pencerede manzara kayar (sonsuz döngü), vagon hafifçe sallanır |
| ☐ | `story/finale_1_waiting` | Night on a hilltop in a stone Anatolian town, an old man with white beard and grey wool cap sitting on stone steps before an unlit tall stone memorial lighthouse, turning with a warm smile toward Defne arriving with Poyraz. | Ateş böcekleri, Dede'nin atkısı rüzgârda |
| ☐ | `story/finale_2_lighting` | Dede and Defne lighting the tall stone memorial lighthouse together, six beams of warm light converging, paper wish lanterns rising into a starry sky, Poyraz sitting beside them. | Fener ışığı yükselir, dilek fenerleri sürekli yükselir (partikül) |
| ☐ | `story/finale_3_dawn` | Dawn on the hilltop, Dede placing his grey wool cap on Defne's head, Poyraz asleep between them, the lit memorial lighthouse behind, soft pink and gold sky. | Gökyüzü renk geçişi, kuşlar |
| ☐ | `story/keepsake_bonus` | Sepia-toned memory: a young boy in an oversized grey wool cap, an old lighthouse keeper grandfather, and a cinnamon dog with a red ribbon on the same hilltop, many years ago. | Sepya kâğıt dokusu, hafif titreyen ışık |

---

## 3. Karakterler

**Rig karakterler** (Defne gibi parçalı): Her parça ayrı şeffaf PNG, eklem noktası (pivot) parçanın üst kenarında. Parça listesi Defne'ninkiyle aynı: `head`, `torso`, `arm`, `leg` (×1, iki bacak için ayna kullanılır), aksesuar.

| ☐ | Dosya | Tür | İstem notu | Canlılık |
| :-: | :--- | :--- | :--- | :--- |
| ☐ | `memory/young_dede_hero.png` + `memory/rig/young_dede_*.png` | Rig (head, torso, arm, leg, cap) | Çocuk Dede tarifi, Defne ile aynı poz ve ölçekte, yandan yürüyen | Defne rig'iyle aynı animasyon sistemi |
| ☐ | `memory/tarcin_hero.png` + `memory/rig/tarcin_*.png` | Rig (body, head, leg_front, leg_back, tail) | Tarçın tarifi, Poyraz ile aynı poz ve ölçekte | Poyraz'ın UV bükme shader'ı |
| ☐ | `ch6/dede_old.png` | Tek parça + ayrı kol | Yaşlı Dede tarifi, oturur pozda, yan profil | Nefes animasyonu, kol hareketi |
| ☐ | `ch2/fisherman_1.png`, `fisherman_2.png` | Tek parça | İskelede ağ tamir eden yaşlı balıkçı / tekneden el sallayan genç balıkçı | Nefes, kol sallama |
| ☐ | `ch5/conductor.png` | Tek parça | Old kind train conductor in a navy uniform and cap, holding a ticket punch | Nefes |
| ☐ | `ch5/passenger_grandma.png` | Tek parça | Elderly woman with a headscarf knitting on a train seat | Örgü şişleri hafif hareket |
| ☐ | `ch5/passenger_child.png` | Tek parça | Small child looking for a lost wooden toy | Zıplama, bakınma |
| ☐ | `ch5/passenger_traveler.png` | Tek parça | Young traveler with a big suitcase struggling to lift it | Bavul sallanır |
| ☐ | `ch6/bendir_player.png` | Tek parça + ayrı kol | Old musician with a bendir frame drum, sitting on a stone step | Vuruşta kol animasyonu ve ritimle parlama |
| ☐ | `ch6/townsfolk_1..3.png` | Tek parça | Kapısında fener tutan kadın / pencereden bakan yaşlı adam / dilek feneri tutan çocuk | Kapı açılınca belirme, nefes |

---

## 4. Canlılar

| ☐ | Dosya | Tür | Canlılık |
| :-: | :--- | :--- | :--- |
| ☐ | `ch2/dolphin.png` | Tek parça, yandan | Kodla zıplama eğrisi, su sıçraması flipbook'u |
| ☐ | `ch2/seagull.png` + `seagull_wing_up.png` | 2 kare | Kanat çırpma (2 kare döngü), süzülme |
| ☐ | `ch3/pigeon_flock.png` | 3–4 kuşlu küçük sürü, 2 kare | Rüzgâr katmanının yönünü gösterir |
| ☐ | `ch2/jellyfish_soft.png` | Tek parça, yumuşak parlak | Yavaş yukarı-aşağı süzülme, fener ışığında parlama (mevcut `jellyfish_mine.png` yerine daha yumuşak versiyon) |

---

## 5. Nesneler ve sahne parçaları

| ☐ | Dosya | İçerik | Bölüm |
| :-: | :--- | :--- | :--- |
| ☐ | `shared/rest_bench_olive.png` | Zeytin ağacı altında ahşap bank | I |
| ☐ | `shared/rest_pier_end.png` | İskele ucu, halat ve babası | II |
| ☐ | `shared/rest_stone_seat.png` | Peri bacası dibinde yassı taş | III |
| ☐ | `shared/rest_tower_step.png` | Kule merdiveninde geniş basamak | IV |
| ☐ | `shared/rest_train_seat.png` | Viyadük manzaralı tren koltuğu | V |
| ☐ | `shared/rest_rooftop.png` | Kiremitli dam kenarı | VI |
| ☐ | `ch4/shelter_boat.png` | Ters çevrilmiş eski balıkçı teknesi (sığınak) | IV |
| ☐ | `ch4/debris_basket.png`, `debris_net.png`, `debris_plank.png` | Rüzgârda uçuşan sepet, ağ, tahta | IV |
| ☐ | `ch4/brass_mirror.png`, `glass_prism.png` | Döndürülebilir pirinç ayna ve cam prizma (üstten-yandan görünüm) | IV |
| ☐ | `ch5/samovar.png`, `tea_glass.png`, `wooden_toy.png` | Semaver, ince belli çay bardağı, tahta oyuncak | V |
| ☐ | `ch3/burner_flame` | Brülör alevi, flipbook 12 kare (siyah arka planda video → karelere bölünecek) | III |
| ☐ | `ch2/oar_splash` | Kürek sıçraması, flipbook 8 kare | II |
| ☐ | `memory/olive_harvest_cloth.png` | Zeytin toplama örtüsü ve dökülen zeytinler | Anı |
| ☐ | `memory/rooftop_night_sky.png` | Yıldızlı gök, katmanlı (L0 gök, L1 yıldızlar, L2 dam) | Anı |

---

## 6. Hatıra eşyaları (Anı Kutusu + anı geçişi)

Her biri **512×512 şeffaf**, yakın plan, sıcak ışıklı. Ayrıca normal map üretilecek (anı geçişinde ışık eşyanın üzerinde gezinecek).

| ☐ | Dosya | İstem |
| :-: | :--- | :--- |
| ☐ | `keepsake/pocket_lantern.png` | Small old brass pocket lantern with a carved letter "T" |
| ☐ | `keepsake/bottle_note.png` | Old glass bottle with a rolled yellowed note inside |
| ☐ | `keepsake/red_ribbon.png` | Faded red ribbon tied in a bow, from a dog collar |
| ☐ | `keepsake/keeper_journal.png` | Worn leather lighthouse keeper journal with an oilskin cover |
| ☐ | `keepsake/torn_ticket.png` | Half of an old torn paper train ticket, stamped |
| ☐ | `keepsake/wish_paper.png` | Small folded wish paper with childish handwriting (no readable text) |

---

## 7. Arayüz

| ☐ | Dosya | İçerik |
| :-: | :--- | :--- |
| ☐ | `ui/letter_paper.png` | Eski, hafif sararmış mektup kâğıdı dokusu (1376×768, ortası boş) |
| ☐ | `ui/verb_*.png` | 10 fiil ikonu: keşfet, kürek, brülör, sığın, ayna, denge, ezgi, sallama, çark, yıldız. Tek renk, el çizimi hissi |
| ☐ | `ui/ink_spread_mask.png` | Anı geçişi için mürekkep yayılma maskesi (siyah-beyaz, 1024×1024) |
| ☐ | Font | El yazısına yakın, Türkçe karakter destekleyen ücretsiz bir font (Google Fonts'ta OFL lisanslı, örneğin "Caveat"). Lisans dosyası projeye eklenecek. |

---

## 8. Sesler (Freesound CC0, Sonniss GDC veya incompetech)

| ☐ | Ses | Not |
| :-: | :--- | :--- |
| ☐ | Kürek: sol ve sağ (2–3 varyasyon) | Pitch'i hafifçe rastgele değiştir |
| ☐ | Dalga köpüğü, sandal gıcırtısı, martı | II |
| ☐ | Yunus sıçraması | II |
| ☐ | Brülör alevi (başlangıç, döngü, bitiş) | III |
| ☐ | Güvercin kanat sesleri | III |
| ☐ | Lodos uğultusu: uyarı yükselişi ve sert esinti | IV, ritimle senkron |
| ☐ | Pirinç mekanizma, ayna dönme tıkırtısı | IV |
| ☐ | Tren: ray tıkırtısı döngüsü, düdük, tünel giriş uğultusu | V |
| ☐ | Çay bardağı ve kaşık şıngırtısı, semaver | V |
| ☐ | Bendir vuruşları (3 farklı ton) | VI |
| ☐ | Kalabalık uğultusu (uzaktan, yumuşak) | VI |
| ☐ | Sayfa çevirme, kâğıt hışırtısı | Mektup ve hikâye panoları |
| ☐ | Müzik kutusu / tek enstrüman sakin melodi | Anılar |
| ☐ | Köpek: kısa mutlu havlama, koklama, inleme | Poyraz ve Tarçın |

Her CC BY ses Credits ekranına ve `ASSET_NOTES.md`'ye eklenecek.

---

## 9. Üretim sırası

1. `story/story_ch2_glimpse` (stil testi + en önemli pano)
2. Bölüm II varlıkları: yunus, martı, kürek sıçraması, iskele, sesler
3. Prolog ve iz panoları
4. Diğer bölümler `OYNANIS_TASARIMI.md` sırasıyla
5. Final panoları
6. Faz 2: çocuk Dede, Tarçın, anı varlıkları
