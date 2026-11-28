# Lanternbound — Asset & Ses Kaynak Notları

> Son güncelleme: 27.11.2026 (`ANTIGRAVITY_GOREVLER.md` Görev 1 & Asset Politikası)

## 1. Müzik ve Ortam Sesleri (`godot/assets/audio/*.ogg`)

6 saniyelik sentetik mono WAV döngüler kaldırılmış ve yerlerine tamamı **45+ saniyelik** gerçek OGG Vorbis kayıtlar konmuştur:

| Dosya | Kullanım | Süre | Kaynak / Parça Adı | Sanatçı | Lisans |
| :--- | :--- | :---: | :--- | :--- | :--- |
| `music_title.ogg` | Başlık & Keşif Teması | 102.3 sn | *East of Tunesia* (ISRC USUAN1100246) | Kevin MacLeod (`incompetech.com`) | CC BY 3.0 US |
| `music_battle.ogg` | Savaş Teması | 203.6 sn | *Bushwick Tarantella* (ISRC USUAN1300002) | Kevin MacLeod (`incompetech.com`) | CC BY 3.0 US |
| `ambient_zeytinlik.ogg` | Bölüm I — Zeytinlik Yolu | 63.4 sn | *Cicada orni* (Akdeniz ağustosböceği) | DavidDelon (Wikimedia Commons) | Public Domain |
| `ambient_turkuaz.ogg` | Bölüm II — Turkuaz Koyu | 120.0 sn | *Oceanwavescrushing.ogg* (Kıyı dalgaları) | Luftrum (Wikimedia Commons) | CC BY 3.0 |
| `ambient_perivadisi.ogg` | Bölüm III — Peri Vadisi | 102.4 sn | *Gentle wind after shower* (Vadi rüzgârı) | CutSomeSlackenstein (Wikimedia Commons) | CC BY 4.0 |
| `ambient_fenerburnu.ogg` | Bölüm IV — Fener Burnu | 90.3 sn | *Rain thunder steps* (Sağanak & gök gürültüsü) | ezwa (Wikimedia Commons) | Public Domain |
| `ambient_doguekspresi.ogg` | Bölüm V — Doğu Ekspresi | 148.6 sn | *Taiwan railways EP727 train cars* (Ray sesi) | Jidanni (Wikimedia Commons) | CC0 |
| `ambient_taskasaba.ogg` | Bölüm VI — Taş Kasaba | 57.0 sn | *Nature sounds ambience in a Dordogne pond* (Gece doğa & cırcırlar) | Glaneur de sons (Wikimedia Commons) | CC BY 3.0 |

### Akustik Anadolu / Akdeniz Müzik Alternatifleri (İleride Özel Besteye Geçilirse)
- **Başlık & Keşif (Bölüm I–III):** 90–140 sn, ~75–90 BPM, akustik naylon/klasik gitar + hafif bendir + bağlama/ud motifli, Akdeniz sıcaklığında döngüler (`incompetech.com` CC BY veya Freesound CC0).
- **Kış / Bozkır & Final (Bölüm IV–VI):** Düşük yaylı/akustik bas destekli melankolik halk ezgisi, dikişsiz loop (crossfade ile).
- **Ortam Katmanı İyileştirme Önerileri:** Bölüm I için zeytin yaprağı rüzgârı + Ege kuş sesleri miksi, Bölüm IV için ayrı martı çığlıkları + fener çanı katmanı (Freesound CC0 veya Sonniss GDC paketleri).

---

## 2. Görsel Asset Kuralları ve Hariç Tutulan Paketler

- **Craftpix Pixel Art Paketleri Kullanılmayacak:** `craftpix-net-724983-ocean-and-clouds-free-pixel-art-backgrounds` ve `craftpix-net-926878-free-platformer-game-tileset-pixel-art` tamamen **pixel art** olduğu ve Ege/Anadolu resimsel (painterly) stiline uymadığı için projeye, repoya ve export'a **eklenmemiştir**. Yalnızca `Ocean_7` görseli ileride Bölüm II yeniden resmedilirse kompozisyon referansı olarak not edilmiştir.
- **P2 Kontrolü (`godot/assets/ch3/hero_balloon.png`):** Balon sepetindeki Defne (hasır şapka, turuncu desenli panço, koyu kırmızı atkı) ve Poyraz (kızıl boyun fuları) ana karakter rig tasarımıyla tutarlıdır.
- **VRAM Sıkıştırma:** Tüm büyük arka plan, zemin ve hikâye kartı PNG'leri (`T1_MOB_07`) `compress/mode=2` (`s3tc_bptc` + `etc2_astc`) ve `mipmaps/generate=true` ayarlıdır; yalnızca `poyraz_hero.png` UV bükme shader kenar kalitesi için `compress/mode=0` tutulmaktadır.
