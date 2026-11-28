# Lanternbound (Fener Yolu) — Stüdyo Danışman Ekibi Denetim Raporu

> Bu rapor **Oyun Yönetmeni**, **Sanat & Mobil UX Tasarımcısı**, **QA & Oynanış Testçisi** ve **Baş Godot 4.7 Mühendisi** incelemeleriyle oluşturulmuş tarihi denetimin **güncellenmiş ve doğrulanmış** durum kaydıdır. İlk denetimdeki (4.4 / 10) tüm **P0**, **P1** ve **P2** bulgularının çözüm durumu ve karşılık gelen otomatik test kanıtları aşağıda işlenmiştir.

---

## Stüdyo Karne Tablosu (Güncel Durum Özeti)

| Rol | İlk Puan | Güncel Durum | Test / Doğrulama Kanıtı |
| :--- | :---: | :--- | :--- |
| **Oyun Yönetmeni** | **4.2 / 10** | Tüm 6 bölüm özgün mekaniklere sahip; gerçek StoreService akışı ve zorluk/mühür/fırtına sistemi aktif. | `T1_R2_01..08`, `T5_ADV_25`, `T1_MOB_04..05` |
| **Sanat & Mobil UX** | **5.5 / 10** | Defne eklem pivotları düzeltildi, Ch V–VI özgün asset setleri tamamlandı, çentik/çoklu dokunuş/gamepad & karanlık kontrast cilalandı. | `T1_MOB_01..02`, `T1_VIS_CONTRAST`, `T1_INP_01`, `T5_ADV_26` |
| **QA & Playtester** | **4.5 / 10** | Bölüm II 2. giriş, `digSpot`, Ch III irtifa boss ve atlanabilen final fenerleri çözüldü; Tier 1–5 tam kapsamlı. | `T1_REG_AUDIT_08`, `T3_PW_13..19`, `T4_SCEN_01..17` |
| **Baş Godot Mühendisi** | **4.0 / 10** | `export_presets.cfg`, Web özel loader kabuğu, gerçek OGG/crossfade ses motoru, doku ısıtma ve VRAM sıkıştırması tamamlandı. | `T1_AUD_06`, `T1_PERF_01`, `T1_MOB_06..07`, Web Chromium/Edge testleri |

---

## P0 — Acil / Oyunu Kıran ve Yayın Engelleyici Sorunlar

### 1. Oynanış Kilitlenmeleri (Soft-Lock) & Kırık Mekanikler
- **Bölüm II (`turkuaz`) Tekrar Oynamada Kalıcı Kilitlenme:** **Durum: Çözüldü.**  
  `main.gd` içinde bölüm içi görev takibi kalıcı `GameState.discovered_moments` üzerinden değil oturum bazlı `lit_moments` dizisinden yürütülüyor; 2. girişte şamandıralar (`ch2_buoy1..3`) yeniden etkileşimli ve `mission_done` sıfırdan `3/3` doluyor. Doğrulama: `T1_CH2_03`, `T3_PW_14`, `T1_REG_AUDIT_08`.
- **Toplanamayan `digSpot` Eşyaları (Bölüm I):** **Durum: Çözüldü.**  
  `PoyrazCompanion.dig_at(target_px)` ve `main.gd` `_trigger_whistle()`/`_trigger_dig_spot()` bağlantısıyla `c1_d1` ve `c1_d2` kazı noktaları toplanabiliyor ve Bölüm I %100 tamamlanabiliyor. Doğrulama: `T1_CH1_05`, `T3_PW_10`, `T4_SCEN_07`, `T1_REG_AUDIT_08`.
- **Bölüm III (`perivadisi`) Balon İrtifa / Boss & Kontrol Hatası:** **Durum: Çözüldü.**  
  Encounter tetiklemesi yüksek irtifada (`altitude = 0.95`) dahil yakalanıyor (`enc_ch3_gale`), mobilde `btn_down` iniş tuşu ve gamepad `move_down` bağlı. Doğrulama: `T1_CH3_02`, `T1_R2_04`, `T4_SCEN_09`, `T1_REG_AUDIT_08`.
- **Atlanabilen Final Fenerleri & Çift Oynayan Slaytlar:** **Durum: Çözüldü.**  
  `required_moments` (`ch4_fresnel`, `ch5_whistle`, `ch6_home`) tamamlanmadan bölüm sonu geçidi engelleniyor; boss ve final anıları ayrı `victory_slide_id` / `slide_id` kimlikleriyle tekil oynatılıyor. Doğrulama: `T1_CH4_03..04`, `T1_CH6_04`, `T3_PW_17..19`, `T1_REG_AUDIT_08`.

### 2. Bölüm IV, V, VI Mekanik & Asset Eksikliği
- **Bölüm V (`doguekspresi`) Tren Modu & Assetleri:** **Durum: Çözüldü.**  
  `DefneController` tren vagonu sarsıntı/rüzgârı ve ray/balast gölgelendiricisi (`rail_ballast`), `assets/ch5/` özgün tren assetleri (`coal_tender_car.png`, `cargo_crate_platform.png` vb.), semaver ve buhar valfi mekanikleri eklendi. Doğrulama: `T1_CH5_01..05`, `T1_R2_06`, `T5_ADV_26`.
- **Bölüm VI (`taskasaba`) Asset Yokluğu:** **Durum: Çözüldü.**  
  `assets/ch6/` özgün Taş Kasaba assetleri (`mosaic_stair_terrace.png`, `festival_arch_bridge.png` vb.) ve 4 fener ritüeli + karanlık ayrımı eklendi. Doğrulama: `T1_CH6_01..05`, `T1_VIS_CONTRAST`, `T5_ADV_26`.
- **Tek Tip Zemin:** **Durum: Çözüldü.**  
  `ChaptersData` ve `ChapterWorld` bölümlere özel `ground_tex` ve 5 farklı `ground_shader_mode` (`grass`, `ochre`, `storm_stone`, `rail_ballast`, `cobble`) kullanıyor. Doğrulama: `T1_CORE_03`, `T1_CH4_02`, `T1_CH5_05`, `T1_CH6_05`.

### 3. Karakter Rig & Görsel Hata Düzeltmeleri
- **Defne Rig Pivot & Uzuv Eksikleri:** **Durum: Çözüldü.**  
  `defne_controller.gd` eklem pivotları (`HIP_Y`, `TORSO_BASE_Y`, `HEAD_BASE_Y`, `SCARF_BASE_Y`, `ARM_BASE_Y`) ve `arm.add_child(lantern)` hiyerarşisiyle yürüyüş/zıplama animasyonları düzeltildi. Doğrulama: `test_m4.gd`, `DefneController` birim testleri.
- **Bölüm II Çift Kürek:** **Durum: Çözüldü.**  
  Fazladan `Polygon2D` kürek kaldırıldı (`sandal_boat.png` kendi küreğini taşıyor). Doğrulama: `T1_CH2_02`.
- **Görünmez / Kayık Ledge Çarpışması:** **Durum: Çözüldü.**  
  `_build_ledge()` çarpışma kutusu ve sprite konumları hizalandı; üst yürüme yüzeyine `LedgeRimLine` ve toprak altı dolgu/çökme köprü senkronu eklendi. Doğrulama: `T3_PW_11`, `T1_VIS_CONTRAST`.

### 4. Mobil Kontroller, Safe Area & Mağaza Engelleri
- **Kırık Multi-Touch & Klavye/Gamepad Odağı:** **Durum: Çözüldü.**  
  `TouchScreenButton` çoklu dokunuşa geçildi, overlay geçişlerinde `release_all_inputs()` eklendi; `Space` yalnızca zıplamaya (`interact = E / JOY_BUTTON_X`), menü ve savaş içi D-Pad/klavye odak stili (`0.42 s` + `0.12 s` basılı tutma tekrarı) ve canlı cihaz ipucu değişimi eklendi. Doğrulama: `T1_MOB_01`, `T1_INP_01`, `T4_SCEN_17`, `T5_ADV_01`.
- **Safe Area, Android Geri Tuşu & Yaşam Döngüsü:** **Durum: Çözüldü.**  
  `HudOverlay.apply_safe_area()`, `NOTIFICATION_WM_GO_BACK_REQUEST`, `open_pause()` ve arka plan duraklatması eklendi. Doğrulama: `T1_MOB_02..03`, `T4_SCEN_02`, `T4_SCEN_05`, `T4_SCEN_16`.
- **Sahte IAP, Export Preset & Web Yükleyici:** **Durum: Çözüldü.**  
  `StoreService` gerçek satın alma/geri yükleme akışı ve ödeme duvarı (`IAP`) eklendi; `godot/export_presets.cfg` Android/iOS/Web hazırlandı; `godot/web/custom_shell.html` ve `web_build/_headers` ile özel HTML5 kabuğu kuruldu. **Durum: Açık (Bilinen Kısıt):** Windows üzerindeki Playwright WebKit `v2083` ikilisi `wasm-simd` içermediğinden simüle mobilde WebAssembly SIMD derleme hatası verir; gerçek iOS 16.4+ Safari WebKit'te `wasm-simd` desteklidir, Desktop Chrome/Edge ve Mobile Chrome emülasyonunda `0` hata ile doğrulanmıştır.

---

## P1 — Yüksek Öncelikli Tasarım, Sanat & Performans İyileştirmeleri

1. **Savaş Çeşitliliği, Aktif Savunma & Gerçek Hit-Stop (`battle_overlay.gd`):** **Durum: Çözüldü.**  
   - 6 bölüm boss/ara çatışma ruhları ve mekanikleri (`mist`, `armor_regen`, `accel_bar`, `double_strike`, `echo_mimic`, `phase2_enrage`, 3. faz Şafak Çekirdeği), aktif parry, kilit kırma sersemletmesi, iskalamaya açık timing çubuğu, tüm arenaya dokunma/A tuşu ile vuruş ve gerçek vuruş duraklatma (`_hit_stop`, `40–65 ms` + dünya engel `45 ms`) eklendi. Doğrulama: `T1_R3_01..06`, `T1_CMB_HITSTOP`, `T5_ADV_24..25`.
2. **Bölüm II & III Companion Tutarsızlığı:** **Durum: Çözüldü.**  
   - Bölüm II'de `summon_dolphin` zıplayan Yunus aktörleri, Bölüm III'te `trigger_wind_lantern` eklendi. Doğrulama: `T1_CH2_04`, `T1_CH3_04`, `T3_PW_13`, `T3_PW_15`.
3. **Anlatı, Defter & Hikâye Slaytları:** **Durum: Çözüldü.**  
   - Dede'nin Hatıra Defteri tam anı metinlerini ve yıldızları gösteriyor; eksik 5 slayt özgün illüstrasyonlara kavuştu; alt akış yazıları kelime bazlı solma efektine (`caption_words_box`) ve hikâye kartlarına (`story_card_panel`) geçirildi. Doğrulama: `T1_PROL_05`, `T1_CH1_06`, `T1_CH4_05`, `T1_CH5_05`, `test_m4.gd` (`F21`), `T5_ADV_24`.
4. **Mobil Ses, Performans & Kamera/Kontrast Cilası:** **Durum: Çözüldü.**  
   - `AudioStreamGenerator` müzik sentezleyicisi kaldırılıp `ASSET_NOTES.md` belgeli `>= 45 s` gerçek `.ogg` döngülerine + `0.8 s` crossfade + Başlık ekranı `Emeği Geçenler / Credits` modalına geçildi (`T1_AUD_06`, `test_m4.gd`).
   - Büyük PNG'ler VRAM sıkıştırmalı (`compress/mode=2`, `T1_MOB_07`), doku ısıtma kuyruğu `battle_open_ms = 15.51 ms` (`T1_PERF_01`), `PointLight2D <= 8` bütçeli (`T1_MOB_08`, `T1_VIS_CONTRAST`), kamera sarsıntısı Wave-Bob ayrıştırmasıyla `boat` modunda `0.000 px` Y sapmalı (`T1_CAM_JITTER`, `godot/FEEL_METRICS.md`).

---

## P2 — Yayın Cilası, Konfor ve Görsel Doğrulama

- **Onboarding İpuçları, Locale Algılama, Dinamik TR/EN & Font Alt Sınırı (`>= 16px`):** **Durum: Çözüldü.** (`T1_I18N`, `T1_INP_01`, `test_m4.gd` F21.13–15, `T4_SCEN_03`, `T4_SCEN_16`).
- **P2 Görsel Doğrulama (`godot/assets/ch3/hero_balloon.png`):** **Durum: Çözüldü.**  
  Dosya görsel olarak incelendi: sepet içindeki **Defne** hasır şapkası, sıcak turuncu pançosu ve uçuşan koyu kırmızı atkısıyla; yanındaki **Poyraz** ise kızıl-turuncu bandanalı açık sarı Anadolu çoban köpeği tasarımıyla `defne_hero.png` ve `poyraz_hero.png` (dokunulmayan 12x10 `ArrayMesh` 720 vertex rig) karakter tutarlılığını eksiksiz korumaktadır.
