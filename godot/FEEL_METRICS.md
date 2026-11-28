# Lanternbound (Fener Yolu) — Oynanış Hissiyatı, Fizik ve Telemetri Metrikleri

Bu belge, **Lanternbound** projesindeki hareket/atlama fiziğini, vuruş duraklatma (hit-stop) sürelerini, karanlık bölüm kontrast ölçümlerini, kamera sarsıntı denetimini ve GPU doku ön yükleme telemetrisini kaynak koddan ve otomatik test çalıştırmalarından doğrudan alınan verilerle belgeler.

---

## 1. Hareket ve Zıplama Fiziği (`scripts/player/defne_controller.gd`)

`1 dünya birimi (u) = 64.0 px` (`ChaptersData.WORLD_SCALE`).

| Parametre / Mod | Sabit / Değer | Türetilmiş Oynanış Metriği |
| :--- | :--- | :--- |
| **Yürüme Hızı (`SPEED`)** | `270.0 px/s` (`4.22 u/s`) | Bond Aura (`bond >= 75.0`, `1.10x`) ile `297.0 px/s` (`4.64 u/s`) |
| **Yer / Hava İvmelenmesi** | Zemin: `1650.0 px/s²` · Hava: `900.0 px/s²` | Zemin hızlanması anlık tepki (~`0.16 s`), hava yön kontrolü yumuşak |
| **Zıplama Hızı (`JUMP_VELOCITY`)** | `-620.0 px/s` (ilk yatay itki `>= 280.0 px/s`) | Hareketli zıplamada ek momentum garantisi |
| **Yerçekimi (`GRAVITY`)** | `1420.0 px/s²` | Net düşüş hissiyatı, süzülme yok |
| **Maksimum Zıplama Yüksekliği** | `v² / (2g) = 135.35 px` (`2.11 u`) | Tüm standart platform ve çalı engellerini rahatça aşar |
| **Çıkış / Toplam Havada Kalış** | Yükselme: `0.437 s` · Toplam (düz zemin): `0.873 s` | Yatay düz zıplama menzili: ~`244.5 px` (`3.82 u`, aura ile `4.20 u`) |
| **Coyote Time (`coyote_timer`)** | `0.15 s` (`9 kare @ 60 FPS`) | Uçurum kenarı affediciliği |
| **Jump Buffer (`jump_buffer_timer`)** | `0.15 s` (`9 kare @ 60 FPS`) | İnişten hemen önce basılan zıplama tuşunu hatırlar |
| **Sandal Modu (`turkuaz`)** | Taban: `245.0 px/s` (kürek tepe `1.35x`), `boat_hop_vy = -440.0`, yerçekimi `1100.0` | Wave-Hop tepe yüksekliği `88.0 px`, toplam süre `0.80 s` |
| **Balon Modu (`perivadisi`)** | İrtifa `[0.08, 0.95]`, çıkış `+0.32/s`, iniş `-0.04/s` | Rüzgâr bantları: alçak `0`, orta `-85`, yüksek `+310 px/s` |

---

## 2. Gerçek Vuruş Duraklatma (Hit-Stop) (`battle_overlay.gd`, `chapter_world.gd`, `main.gd`)

- **Oyuncu Hasar Aldığında (Savaş):** `40 ms` (`0.04 s`) — `_in_hit_stop = true`, `_active_tweens` ve arena parçacıkları (`speed_scale = 0.0`) donarken kıvılcım/hasar metinleri (`_vfx_tweens`) ve `ignore_time_scale` zamanlayıcısı akmaya devam eder.
- **Standart Düşman Vuruşu (Savaş):** `45 ms` (`0.045 s`) — Parlama ve çarpma halkası dondurulan karede başlar, duraklatma bitince geri tepme (recoil) tetiklenir.
- **Ağır / Kritik Vuruş (Savaş):** `65 ms` (`0.065 s`).
- **Dünya Engel Çarpışması (`_on_hazard_hit`):** `30 ms` (`0.030 s`) — `world.trigger_hit_stop(0.030)` (`ChapterWorld._physics_process` sabit adım sayacı) `DefneController.hit_stop_frozen` bayrağıyla çarpışmayı 2 kare vurgular (donma sırasında basılan `jump` tamponlanır), ardından sekme uygulanır.
- Doğrulama testi: `T1_CMB_HITSTOP` (`PASS`, `0` yetim düğüm).

---

## 3. Kamera Sarsıntı (Jitter) Denetimi ve Wave-Bob Ayrıştırması (`T1_CAM_JITTER`)

`ChapterWorld` kamerasında `position_smoothing_enabled` ile manuel `lerp` arasındaki çift yumuşatma kaldırılmış (`position_smoothing_enabled = false`), üssel kare hızından bağımsız yumuşatma (`1.0 - exp(-6.5 * delta)`) uygulanmış ve Sandal (`boat`) modunda `±7 px` dalga salınımı kamera Y hedefinden ayrıştırılmıştır (Wave-Hop `boat_hop_y` hariç).

120 karelik sürekli sağa hareket ölçümü (`[CAM_JITTER]`):

| Mod | Yön Tersine Dönüş (X) | Yön Tersine Dönüş (Y) | Toplam Dikey Sapma (`y_span`) | Durum |
| :--- | :---: | :---: | :---: | :--- |
| **`walk` (Bölüm I)** | `0` | `2` (tepe eğimi takibi) | `4.091 px` | `PASS` |
| **`boat` (Bölüm II)** | `0` | `0` | `0.000 px` | `PASS` (Dalga salınımı `0.000 px`) |
| **`balloon` (Bölüm III)** | `0` | `2` | `1.434 px` | `PASS` |

---

## 4. Karanlık Bölüm (Bölüm IV & VI) OpenGL Kontrast Denetimi (`audit_contrast_opengl.gd`)

OpenGL 3.3 (`--rendering-driver opengl3`) altında HUD gizliyken `contrast_ch1..ch6.png` yakalanarak göreli parlaklık ($Y = 0.2126R + 0.7152G + 0.0722B$) ölçülmüştür (`PointLight2D <= 8` bütçesi korunarak `WalkableRimLine`, `LedgeRimLine`, `HazardRimGlow` ve `SilhouetteRim` kullanılmıştır):

| Bölüm | `Y_player` | `Y_ground` | `Y_bg` (Gökyüzü/Arka) | `ratio_player_bg` | `diff_ground_bg` |
| :--- | :---: | :---: | :---: | :---: | :---: |
| **1. Zeytinlik Yolu (`zeytinlik`)** | `0.2797` | `0.4177` | `0.2811` | `1.004` | `0.1366` |
| **2. Turkuaz Koyu (`turkuaz`)** | `0.4591` | `0.6905` | `0.5321` | `1.143` | `0.1584` |
| **3. Peri Vadisi (`perivadisi`)** | `0.3650` | `0.3909` | `0.7582` | `1.947` | `0.3673` |
| **4. Fener Burnu (`fenerburnu`)** | `0.2036` | `0.1780` | `0.3755` | `1.677` | `0.1974` |
| **5. Doğu Ekspresi (`doguekspresi`)** | `0.2716` | `0.1317` | `0.6451` | `2.161` | `0.5135` |
| **6. Taş Kasaba (`taskasaba`)** | `0.1836` | `0.1484` | `0.3552` | `1.735` | `0.2068` |

---

## 5. GPU Doku Ön Yükleme ve İlk Kare Performans Ölçümü (`T1_PERF_01`)

`Main` içindeki `WarmupLayer` (kare başına `2` adet `32x32` mikro çizim) ve `BattleOverlay._halo_grad_cache` sonrası ölçümler (`[PERF_WARMUP]`):

- Önceden ısıtılan doku sayısı: `28`
- Bölüm kurulum süresi (`setup_ms`): `28.02 ms`
- Bölüm yükleme sonrası tepe kare süresi (`post_load_max_ms`): `10.54 ms`
- İlk savaş açılış süresi (`battle_open_ms`): `15.51 ms` (< `100 ms` hedefi)
- İlk savaş sonrası tepe kare süresi (`post_battle_max_ms`): `13.02 ms` (< `33 ms`)
