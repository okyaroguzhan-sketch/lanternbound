# Lanternbound — Bölüm Oynanış Tasarımı

> Hazırlayan: Claude, 27.11.2026. Kaynak: `player/defne_controller.gd`, `world/chapter_world.gd`, `data/chapters_data.gd`.
> Hikâye bağlamı için `HIKAYE_TASLAGI.md` dosyasına bakın (Dede'nin İzinde).

## Temel ilke: Her bölüme bir fiil

Şu an 6 bölümden 5'i aslında aynı platform oyunu. Sadece karakterin altındaki araç değişiyor: sandal zıplıyor, fener kulesinde ve trende diken çalılar (`bramble`) var. Her bölüm **tek bir yeni fiil** öğretmeli ve zorluk o fiilden gelmeli.

| Bölüm | Şu anki his | Yeni fiil | Zorluk neden gelecek |
| :--- | :--- | :--- | :--- |
| I Zeytinlik | Platform | **Keşfet ve iz sür** | Zıplama, Poyraz'la iz takibi (temel bölüm) |
| II Turkuaz Koy | Zıplayan sandal | **Kürek çek, suyu oku** | Ritim ve dalga zamanlaması |
| III Peri Vadisi | Yukarı/aşağı balon (iyi temel) | **Isıt, rüzgârı oku** | Ataletli irtifa ve rüzgâr katmanları |
| IV Fener Burnu | Çalılı platform + itiş | **Sığın, ışığı yönlendir** | Lodos ritmi ve ışık bulmacası |
| V Doğu Ekspresi | Çalılı platform | **Dengede dur, yardım et** | Sallanan tren, tünel uyarıları |
| VI Taş Kasaba | Platform + sıralı fener | **Ritmi hatırla, ışığı yay** | Ezgi hafızası ve ışık zinciri |

**Ortak kurallar:**
- **Ölüm yok, aksama var.** Hata yapınca karakter ölmez. Yavaşlarsın, sarsılırsın, birkaç adım geri gidersin. Oyun huzurlu kalır, ama hata yine de hissedilir.
- **Her bölüm 4 perdeli:** 1. Güvenli öğrenme alanı → 2. Fiilin gelişmesi → 3. İki fikrin birleşmesi → 4. Dinlenme noktası ve Dede'nin izi → boss → bölüm sonu.
- **Diken çalısı sadece karada.** Deniz, gökyüzü, kule ve tren kendi tehlikelerini kullanmalı.
- **Tek dokunmatik düzen:** Sol başparmak hareket için, sağ başparmak bölümün fiili için. Bölüm başında fiilin ikonu 2 saniye görünür.

---

## Bölüm I — Zeytinlik Yolu: "Keşfet ve iz sür"

**Şu an:** Zıplama, diken çalısı, yuvarlanan taş, şalter ve kapı, kazı noktaları. Temel platform bölümü olarak doğru, öyle kalmalı.

**Eklenecekler (küçük):**
- **Poyraz ile iz sürme:** Islık tuşu (`whistle`) Poyraz'ı koklamaya yollar. Dede'nin ayak izleri birkaç saniye boyunca altın renkte parlar ve bazen gizli bir yolu gösterir. Hikâyeyle birebir bağlantılı.
- **Kazı noktaları:** Denetim raporunda bağlı olmadığı yazıyordu, Poyraz'ın kazma komutuna bağlanmalı.
- Yuvarlanan taşlar ve çalılar kalabilir. Bu bölüm oyuncuya zıplamayı ve keşfetmeyi öğretiyor.

**Kabul kriteri:** Islık sonrası iz görünüyor ve en az 1 gizli yolu açıyor. 2 kazı noktası da toplanabiliyor (`7/9` takılması bitti).

---

## Bölüm II — Turkuaz Koy: "Kürek çek, suyu oku" (ÜCRETSİZ KISMIN SONU, en önemli bölüm)

**Şu an:** `mode == "boat"` içinde zıplama tuşu sandalı hoplatıyor (`boat_hop_vy = -440`). Resif, dalga, denizanası ve girdapların hepsi `jumpable: true`. Dalga sadece görsel bir sinüs.

**Yeni çekirdek:**
1. **Kürek ritmi:** Sol ve sağ küreğe sırayla basılır. Dokunmatikte ekranın sol ve sağ alt yarısı, klavyede A/D ya da ←/→, gamepad'de LB/RB veya sol ve sağ tetik. İdeal ritim kürek başına 0,45–0,7 sn.
   - Ritim doğruysa hız birikir (maksimum ~305 px/sn). Aynı tarafa iki kez basınca sandal hafifçe döner ve yalpalar, hız düşer. Hiç basılmazsa akıntıyla sürüklenir.
   - Her doğru vuruşta kürek su sesi ve küçük bir köpük izi oluşur. Ritim HUD'da değil, sesle ve görüntüyle hissedilir.
2. **Dalga kabarması (zıplamanın yerine):** Bölüm boyunca yavaş, görünür dalga kabarmaları akıyor (dalga boyu ~600 px, periyot ~3,5 sn). Sandal dalgayla yükselip alçalıyor.
   - **Resifler** dalga çukurunda yüzeye çıkar, dalga tepesindeyken suyun altında kalır. Doğru anda geçmek gerekir. Kaya yüzeydeyken altından görünür bir köpük çıkar, bu da ipucu verir.
   - **Sörf:** Dalganın ön yamacında kürek çekersen 1,5 sn hız artışı kazanırsın.
3. **Fenerle yön bulma (3. perde, gün batımı):** Ekran **kararmaz**, renk mora ve turuncuya kayar. Suyun altındaki resif gölgeleri ancak fenerin ışık konisi (sandalın önünde ~350 px) içinde görünür. Poyraz pruvada tehlikeden ~2 sn önce havlar. Şamandıra yakıldıkça ilerideki kanal kalıcı olarak aydınlanır.
4. **Yunuslar ve akıntılar:** 2. perdede yunuslar çıkar (gerçek bir sprite gerekiyor, `toast.dolphin` var ama aktör yok). Yunusların arkasındaki akıntıya girersen ritim tutmadan da hızlı gidersin. Ters akıntıda ritmi korumak zorundasın.
5. **Denizanaları:** Zıplanarak geçilmez. Yavaşça yukarı aşağı süzülürler. Fener ışığında yumuşak parlarlar ve üzerlerinden değil, aralarından geçilir. Değersen ölmezsin, sandal sarsılır ve yavaşlar.

**Bölüm akışı:**
1. **Sakin koy (0–60):** Sadece kürek ritmi. Martılar, iskele, balıkçılar. Tehlike yok.
2. **Açık deniz (60–160):** Dalga kabarmaları, ilk resifler, sörf, yunus akıntısı, 1. şamandıra.
3. **Kayalıklar (160–280):** Resif dizisi, denizanaları, ters akıntı, 2. şamandıra, dinlenme noktası (iskeleye bağlı sandal izi).
4. **Gün batımı kanalı (280–360):** Fenerle yön bulma, 3. şamandıra, Anafor boss'u, ardından Dede'yi karşı kıyıda görme sahnesi.

**Boss — Anafor Ruhu:** Sandalın etrafında yavaşça dönen bir girdap. Akıntı seni merkeze çekiyor. Akıntının tersine ritimle kürek çekerek kenarda kalıyorsun. Üç kez dalga tepesi geldiğinde fenerini kaldırıyorsun (sağ başparmak). Savaş ekranı açılmaz, boss dünyanın içinde çözülür. Ayrı bir savaş ekranı istenirse mevcut `armor_regen` mekaniği korunabilir.

**Kod notları:**
- `defne_controller.gd` `mode == "boat"` dalı: `boat_hop_*` ve zıplama girdisi kaldırılır. `oar_left` ve `oar_right` girdileri eklenir (`project.godot`), `oar_phase` yerine bir ritim zamanlayıcısı kullanılır.
- Dalga, tek bir fonksiyon olmalı: `sea_height(x, t)`. Hem sandal pozisyonu, hem resiflerin görünürlüğü, hem de su görseli (`sea_waves_band`) bu fonksiyonu kullanmalı. Böylece görüntü ile fizik her zaman uyuşur.
- `chapters_data.gd`: `jumpable` alanları deniz tehlikelerinden kaldırılır. Resiflere `"surface_phase"` alanı eklenir.

**Kabul kriteri:**
- Bölüm II'de zıplama tuşu hiçbir şey yapmıyor.
- Ritimli kürek, ritimsiz kürekten en az %40 daha hızlı.
- Resif çarpışması sadece resif yüzeydeyken oluyor. Bunu test et: dalga tepesinde geçiş = 0 çarpma.
- Otomatik pilot testi (bot doğru ritimle kürek çekiyor) bölümü 6 dakikanın altında bitiriyor.

---

## Bölüm III — Peri Vadisi: "Isıt, rüzgârı oku"

**Şu an:** Bu bölümün temeli zaten iyi. İrtifa 3 katmana bölünmüş: alt katmanda rüzgâr yok, ortada geriye (`-85`), üstte hızlı ileriye (`310`). Ama irtifa doğrudan değişiyor (`v_in * 0.32`), balon gibi değil asansör gibi hissettiriyor. Rüzgâr da görünmüyor, oyuncu katmanları ancak deneyerek öğreniyor.

**Yeni çekirdek:**
1. **Brülör ve atalet:** Sağ başparmak **basılı tutulunca** brülör yanar (alev sesi ve ışık). Hava ısınır, balon **gecikmeli** yükselir. Bırakınca yavaşça soğur ve alçalır. Hızlı alçalmak için kısa bir "hava bırakma" hareketi (aşağı kaydırma) var. Bu ataletli his, bölümün asıl zorluğu ve keyfi olur.
2. **Görünür rüzgâr:** Her katmanda rüzgâr yönü dünyada görünür. Güvercinler, baca dumanları, uçuşan yapraklar ve kumaş bayraklar katmanın yönünde hareket eder. HUD'daki rüzgâr göstergesi (`update_wind_gauge`) küçük bir yardımcı olarak kalabilir.
3. **Termaller:** Peri bacalarının üstünde sıcak hava sütunları var (kodda `thermals` mevcut). İçine girince brülör yakmadan yükselirsin. Ama içinde kalırsan çok yükseğe çıkıp hızlı akıma kapılırsın.
4. **Kayalık kuşlar:** `rock_falcon` düşman değil, yuvasını koruyan bir kuş. Yuvaya çok yaklaşırsan balonu iter. Kartalı ürkütmeden, yuva çevresinde nazikçe dolaşmak gerekir.
5. **İniş:** Bölüm sonunda hedef bir düzlüğe (Dede'nin bıraktığı battaniyenin yanına) yumuşak iniş yapılır. Hızlı inersen sepet zıplar, bir kez daha denersin.

**Bölüm akışı:** Şafakta sakin kalkış (sadece brülör) → termaller ve güvercinlikler → üç katmanlı rüzgârla ileri-geri gidip gizli oyuklara ulaşma (secret) → dinlenme noktası (çay) → Vadi Borası boss'u → yumuşak iniş.

**Boss — Vadi Borası:** Rüzgâr katmanlarını sürekli değiştiren bir esinti. Hangi katmanın ileri gittiğini dünyadaki işaretlerden okuyup ona geçmen gerekiyor. Eski raporda boss'un yüksekten atlanabildiği yazıyordu. Bu tasarımda boss bütün yüksekliği kaplıyor, o yüzden atlanamaz.

**Kabul kriteri:** Brülörü bıraktıktan sonra balon en az 0,8 sn daha yükseliyor (atalet). Her katmanın yönü dünyada en az 2 görsel işaretle okunabiliyor. Bölüm III'te zıplama tuşu tek başına yükselme yapmıyor.

---

## Bölüm IV — Fener Burnu: "Sığın, ışığı yönlendir"

**Şu an:** Yürüme moduna Lodos itişi (`lodos`), sığınak duvarları (`shelter_walls`) ve enkaz bölgeleri (`debris_zones`) eklenmiş. Ama tehlikeler yine diken çalısı (3 sabit, 2 devriye). Kulenin içi de platform bölümü gibi.

**Yeni çekirdek:**
1. **Lodos ritmi (dışarıda):** Fırtına rastgele değil, **ritmik** esiyor: ~3 sn sakinlik, ~0,7 sn uyarı, ~2,5 sn sert rüzgâr. Uyarıyı sesten (uğultu yükselir), Poyraz'dan (kulaklarını geri yatırır) ve dünyadan (çimenler eğilir) anlarsın. Rüzgâr eserken açıktaysan geri itilirsin. Sığınağın (taş duvar, kaya, ters dönmüş tekne) arkasındaysan güvendesin. Sığınaklar arasında koşmak bölümün dış kısmının zorluğu.
2. **Pelerin ve fener:** Rüzgâr eserken sağ başparmağı basılı tutarak eğilip feneri korursun: daha az itilirsin ama çok yavaş yürürsün. Bu bir tercih: hızlı mı gideceksin, güvenli mi?
3. **Kulenin içi — ışık bulmacası:** Kulenin içinde artık platform yok. Döner merdivende yukarı çıkarken 3 katta pirinç mekanizma odası var. Her odada dişlileri ve prizmaları döndürerek feneri pencereden denize yönlendiriyorsun. Üç oda sırayla zorlaşıyor: 1 ayna → 2 ayna → ayna ve prizma. En üstte büyük Fresnel merceği yanıyor ve ışık huzmesi fırtınada kaybolan balıkçı teknesini limana yönlendiriyor (mevcut hikâye metni zaten bunu anlatıyor).
4. **Diken çalıları kaldırılır.** Yerlerine uçuşan enkaz (sepet, ağ, tahta) gelir. Bunlar sadece rüzgâr eserken uçar.

**Bölüm akışı:** Burunda ilk sığınaklar (öğretme) → kayalık yol ve sert Lodos (uzun açık alanlar) → dinlenme noktası (kule kapısında baston izi) → Kule içi: 3 ışık bulmacası → Lodos Hayaleti boss'u → Fresnel'i yakma ve teknenin dönüşü.

**Boss — Lodos Hayaleti:** Mevcut `double_strike` mekaniği savaş ekranında kalabilir. Savaş, kulenin tepesinde ve Fresnel yanmadan önce geçiyor.

**Kabul kriteri:** Bölüm IV'te `bramble` kalmadı. Lodos ritmi deterministik ve testte ölçülebilir. 3 ışık bulmacası da otomatik testle çözülebiliyor. Fresnel yanmadan bölüm bitmiyor (eski raporda bu açık vardı).

---

## Bölüm V — Doğu Ekspresi: "Dengede dur, yardım et"

**Şu an:** Yürüme modu. `gaps` (vagon arası boşluk), `steam_vents` ve `dark_tunnels` var, ama tehlikeler yine diken çalısı. Tren hareketi sadece Defne'nin atkısındaki rüzgârda hissediliyor (`train_breeze`).

**Yeni çekirdek:**
1. **Sallanan tren:** Tren raylarda hafifçe sallanıyor. Virajlarda (ekranda raydan ve manzaradan önceden belli olur) vagonun zemini 2–3 derece eğiliyor ve Defne o yöne kayıyor. Tutamaklara tutunarak (sağ başparmak) dengede kalıyorsun. Kaymak ölüm değil, sadece geri gidiyorsun ya da bir yolcuya çarpıp özür diliyorsun.
2. **Vagon içleri — yardım etme:** Tren bölümünün yarısı vagonların **içinde** geçiyor. Bu bölüm oyunun en sıcak ve sosyal bölümü olmalı. Küçük, kısa, savaşsız işler var:
   - Semaverden çay taşı (mevcut `trainTea` anı): bardak dökülmesin diye virajlarda dengede dur.
   - Kaybolan bir çocuğun oyuncağını bul.
   - Yaşlı bir yolcunun bavulunu rafa kaldırmasına yardım et.
   - Her yardım bir hikâye kırıntısı verir: "Bastonlu bir dede de geçen hafta bu trene binmişti…" Dede'nin izi yolcuların sözlerinden çıkıyor.
3. **Vagon çatısı ve tüneller:** Bazı bölümlerde çatıdan geçiyorsun. Tünel yaklaşınca tren düdük çalıyor ve Poyraz havlıyor, 2 sn sonra eğilmen gerekiyor. Tünelin içi kararmıyor: fenerin ışığı tünel duvarına sıcak bir koni çiziyor ve duvarlarda eski yolcu resimleri görünüyor.
4. **Vagon arası atlamaları:** Tek zıplama gereken yer burası. Tren hareket halinde olduğu için zıplarken rüzgâr seni biraz geri itiyor.
5. **Diken çalıları kaldırılır.** Yerlerine: buhar (kısa aralıklarla fışkırır, mevcut `steam_vents`), sallanan bavullar ve kömür vagonundaki tozlar.

**Bölüm akışı:** İstasyon ve biniş → vagon içi (çay, yolcular) → çatı ve ilk tünel → viyadük manzarası ve dinlenme noktası (Erciyes görünümü, kondüktör ve yırtık bilet) → kömür vagonu ve Tünel Yankısı boss'u → Taş Kasaba'ya varış.

**Kabul kriteri:** En az 3 yolcuyla etkileşim var ve her biri hikâyeye bir satır ekliyor. Viraj eğimi ve tünel uyarısı testte ölçülebiliyor. Bölüm V'te `bramble` kalmadı.

---

## Bölüm VI — Taş Kasaba: "Ritmi hatırla, ışığı yay"

**Şu an:** Yürüme modu ve sıralı fener ritüeli (`ritual_order`, yanlış sırada baştan başlıyor). Bendir davulu bir an olarak var. Ekran mor filtreyle karartılmış (`canvas_mod #9ea6c4`).

**Yeni çekirdek:**
1. **Işık yayılması (karanlığa karşı):** Bölüm loş başlar, ama **asla karanlık olmaz**. Her yakılan sokak feneri çevresini kalıcı olarak ısıtır: renkler sıcaklaşır, pencerelerde ışık yanar, kapılar açılır ve kasabalılar dışarı çıkar. Bölüm ilerledikçe kasaba gerçekten canlanır. Oyuncu ilerlemesini manzarada görür.
2. **Ezgi hafızası (ritüel yerine):** Bendirci bir ritim çalar (3, sonra 4, sonra 5 vuruş). Her vuruş bir fenerin rengine karşılık gelir. Defne fenerleri aynı sırayla yakar. Yanlış yaparsan baştan başlamaz: bendirci gülümser ve ezgiyi tekrar çalar. Görsel ipucu ve ses ipucu birlikte verilir, sadece sese dayanmaz (erişilebilirlik).
3. **Çatılar ve kemerler:** Kasabanın üst katlarına çıkmak için çatılar ve kemer köprüler kullanılır. Bölüm I'deki platform becerileri burada geri döner, finalde oyuncu öğrendiklerini tekrar kullanır.
4. **Dilek fenerleri:** Kasabalılara yardım ettikçe (bir dilek kâğıdı ulaştırmak gibi) dilek fenerleri göğe yükselir. Bunlar finaldeki göğü doldurur.
5. **Kasabalılar Dede'yi tanıyor:** "Yaşlı bekçi akşamüstü tepeye çıktı." Son iz, Anıt Fener'in kapısına dayalı baston.

**Bölüm akışı:** Kasaba girişi, loş sokaklar → ilk fenerler ve canlanan meydan → bendirci ve 3 ezgi bulmacası → çatılardan tepeye → dinlenme noktası → Unutuş Gecesi boss'u → Dede ile buluşma ve final.

**Kabul kriteri:** `canvas_mod` başlangıçta en fazla %15 karartma uyguluyor ve her fenerle aydınlanıyor. Ezgi bulmacasında yanlış basmak ilerlemeyi sıfırlamıyor. Anıt Fener yakılmadan final oynamıyor.

---

## Uygulama sırası (Antigravity için)

1. **Bölüm II (deniz):** Ücretsiz kısmın sonu, satış kararını bu bölüm veriyor. İlk bu yapılmalı.
2. **Bölüm I eklemeleri:** İz sürme ve kazı noktaları. Küçük iş, ücretsiz kısmı güçlendiriyor.
3. **Bölüm III (balon):** Temel zaten var, ataletli brülör ve görünür rüzgâr eklenecek.
4. **Bölüm IV (fener burnu)**
5. **Bölüm V (tren)**
6. **Bölüm VI (kasaba)**

Her bölümden sonra:
- e2e testleri çalıştır ve yeni mekanikler için bot veya otomatik pilot testi ekle (rehberdeki "oyunu kendine test ettir" ilkesi).
- Bölümün sürelerini Görev 10'daki sayaçla ölç.
- Yeni çizim gerekiyorsa sahte çizme. `ASSET_NOTES.md` dosyasına istemiyle birlikte yaz. Gerekecek yeni çizimler: yunus, martı, ters dönmüş tekne (sığınak), pirinç ayna ve prizma, yolcular (3–4 kişi), bendirci, kasabalılar.
- **Bir insan oynayıp onaylamadan "bitti" deme.** Rehber: "Ajan seçtiği her sayı, bir insan oynayana kadar tahmindir."

---

# FAZ 2 — Anı Bölümleri (6 ana bölüm bitip test edildikten SONRA, şimdi başlama)

Ana bölümlerin arasında 2–4 dakikalık kısa oynanabilir anılar yer alıyor. Oyuncu bu anılarda **çocuk Dede'yi ve köpeği Tarçın'ı** oynuyor. Her anı tek seferlik, farklı bir mekanik.

| Anı | Yer | Mekanik | Tetikleyici eşya |
| :--- | :--- | :--- | :--- |
| Hasat | I → II arası | Ağacı doğru yerinden sallayıp zeytinleri örtüye düşürmek (ritim) | Pirinç cep feneri |
| Fırtına gecesi | III → IV arası | Fener çarkını parmakla daire çizerek çevirip ışığı döndürmek | Kırmızı kurdele |
| Yeraltı şehri | IV → V arası | Tarçın'ın havlamasının yankısıyla dedeyi bulmak (stereo ses ve görsel dalga halkaları) | Bekçi günlüğü |
| Son akşam | V → VI arası | Damda yıldızları birleştirip takımyıldız çizmek (zorluk yok) | Yırtık bilet |

**Çıkış sürümü için öneri:** Sadece "Hasat" ve "Son akşam". Diğerleri ücretsiz güncellemeyle gelir.

## Geçiş tasarımı (oyun içinde anıya giriş ve çıkış)

**Ne zaman:** Bölüm sonunda, Dede'nin mektubu okunduktan sonra ve bir sonraki bölüm yüklenmeden önce. Anı aynı zamanda bir sonraki bölümün yükleme ekranını gizler. Görev 3'teki texture ısıtma işlemi anı oynanırken arka planda yapılır.

**Giriş (yaklaşık 3 sn):**
1. Mektubun son cümlesinden sonra Defne, bölümde bulduğu gizli eşyayı (tabloda "tetikleyici eşya") çantasından çıkarır. Eşya bulunmadıysa mektubun kâğıdı kullanılır.
2. Kamera eşyaya yavaşça yaklaşır (1,0× → 1,6×, 1,2 sn). Eşya hafifçe parlar.
3. **Renk süzülmesi:** Ekranın rengi kenarlardan merkeze doğru sepya ve kâğıt dokusuna dönüşür, sulu boya yayılması gibi (shader, 1,2 sn).
4. **Ses:** Müzik bus'ına alçak geçiren filtre uygulanır (`AudioEffectLowPassFilter`, 20 kHz → 900 Hz). Ortam sesi kısılır, yerine tek bir enstrümanla basit bir melodi gelir (müzik kutusu, ud ya da gitar).
5. Ekranda kısa bir cümle belirir, Dede'nin sesiyle: *"Ben de senin yaşındayken…"*
6. **Eşleşen geçiş (match cut):** Görüntü açıldığında çocuk Dede, Defne'nin az önce durduğu pozda, aynı eşyayı tutuyor. Tarçın da Poyraz'ın yerinde. Oyuncu aynı karede kimin değiştiğini görüyor.

**Anının içi:**
- Ortak görsel dil: sepya, hafif kâğıt dokusu, kenarlarda vinyet, yumuşak titreyen ışık.
- **Kontrol ipucu tek bir ikon:** Anı başında 2 sn boyunca mekaniğin ikonu görünür (sallama, daire çizme, kulak, yıldız). Yazılı talimat yok.
- **Başarısızlık yok.** Anı sadece hızlı ya da yavaş biter.
- Sağ üstte küçük bir "Atla" butonu olur (ilk oynanışta 3 sn sonra belirir).

**Çıkış (yaklaşık 3 sn):**
1. Anının son karesi, girişteki karenin aynısıdır: çocuk Dede eşyayı tutuyor.
2. Renkler merkezden kenarlara doğru geri gelir (girişin tersi).
3. Filtre kalkar ve ana müzik geri döner.
4. Defne eşyayı tutuyor. Poyraz burnuyla eline dokunur. Kısa bir ses ve tek cümle: *"Dede de buradan geçmiş."*
5. Bir sonraki bölümün başlık kartı açılır.

**Tekrar oynama:** Görülen anılar başlık ekranındaki "Dede'nin Defteri"nden tekrar oynanabilir.

**Teknik notlar:**
- `scripts/ui/memory_transition.gd` (yeni): giriş ve çıkış sırasını yöneten tek bir sahne. Parametreleri: `keepsake_tex`, `memory_scene`.
- Sepya ve sulu boya geçişi için bir `ShaderMaterial` kullanılır. Ekran yakalama (`ViewportTexture`) üzerine maske uygulanır. Maske dokusu bir mürekkep yayılma deseni.
- Anı sahneleri ayrı: `scenes/memories/memory_harvest.tscn`, `memory_stars.tscn`. Ana bölüm koduna bağımlı olmamalı.
- Görsel varlıklar: Çocuk Dede ve Tarçın sprite'ı (yeni çizim, `HIKAYE_TASLAGI.md` §2 stil kurallarıyla). Arka planlar mevcut bölüm çizimlerinden sepya filtreyle üretilebilir.
- **Kabul kriteri:** Geçiş 60 fps'te takılmadan oynuyor. Bir sonraki bölümün yükleme süresi anının içinde gizleniyor. Atla butonu ilk oynanışta 3 sn sonra çıkıyor. Anı, Dede'nin Defteri'nden tekrar açılabiliyor.

---
## v0.11.0 — Uygulananlar (27.11.2026, Claude)

**Bölüm I (3 duraklı şablon)**
- Mola ateşlerinde Dede'nin izi: her kamp feneri yanınca el yazısı not kartı çıkar (3 not).
- Ön plan zeytin ağaçları: Defne arkasına girince yarı saydam olur; gizli köşe (ch1_secret) bir ağacın ardında.
- Uyuyan gölge (enc_ch1_stalker): gözleri kapalıyken yürüyerek yanından geçilirse savaş olmaz, fener +15 ısınır.
- Seçim — Kuru Çeşme (x 214): "Bir köz bırak" (−20 sıcaklık) → gölge daha uzun uyur ve savaşta canı %40 az. "Işığını sakla" → değişiklik yok.

**Bölüm II (deniz)**
- Ritimli kürek (önceden) + gelgit: karşı akıntılar (cur2_2, cur2_4) nefes alıp verir; oklar solunca su durulur, o an geçilir. İlk girişte ipucu.
- Seçim — Yaşlı Balıkçının Ağı (x 240): "Ağı birlikte çöz" (−15 sıcaklık) → fırtına (enc_ch2_squall) canı %30 az, balıkçının feneri yol gösterir.
- 3 mola notu (deniz).

**Dede'nin Haritası**: Bölümler ekranı harita duraklarına dönüştü (kâğıt pusulalar, kalem izi, "Buradasın / Bu yolu yürüdün / Dede bu sayfayı mühürlemiş").
**Temizlik**: Kamp, savaş ve günlükte kalan emojiler kaldırıldı (font desteklemiyordu).

Testler: e2e 231/232 (tek hata: Oyunu_Baslat.bat ortam testi, bu makinede çalışıyor), M1–M4 ve Tier 5 hatasız.

**Fener yansıması**: denizde yanmamış bir şamandıraya ya da gizli koya yaklaşınca suyun üstünde amber bir parıltı yükselir.

**Sıradaki**: Netlify yüklemesi (giriş gerekiyor).

---
## v0.12.0 — 28.11.2026 (Claude)

**Paket boyutu**: web paketi 123 MB → 30 MB. Arka plan ve hikâye görselleri tek formatlı (kayıplı WebP, %85) oldu. Karakterler kayıpsız kaldı. Başlık ve savaş müziği yeniden kodlandı (13 MB → 6 MB).

**Bölüm III–VI şablonu**
- Her bölümde 3 mola notu (dedenin izi; unutma teması Fener Burnu'nda açılıyor).
- Seçimler: Komşu Balon (III), Kıyıdaki Tekne (IV), Yalnız Yolcu (V), Sönmüş Fener (VI). "Paylaş" seçeneği 15 sıcaklığa mal oluyor, bölüm sonu ruhunu %30 zayıflatıyor.
- Seçimler kayda geçiyor (kind_choices). Son mektup, paylaşılan ışık sayısına göre 3 farklı kapanış satırı alıyor (4+ / 1–3 / 0).

**Poyraz'ın burnu**: Islık çalınca temizlenecek ya da kazılacak bir şey yoksa Poyraz en yakın gizli anıyı veya toplanmamış ışığı kokluyor ve yönünü (ileri/geri, yakın/uzak) söylüyor.

**Mağaza**: MAGAZA_METINLERI.md (TR/EN başlık, kısa ve uzun açıklama), web_build/privacy.html (gizlilik politikası; iletişim e-postası eklenecek).

---
## v0.13.0 — 28.11.2026 (Claude)
- **Ayarlar**: Titreşim aç/kapa, Yazı Boyutu (Normal/Büyük, okuma metinleri %20 büyür). Kayda geçiyor. Bütün titreşimler GameState.haptic() üzerinden.
- **Ses**: Kürek için su sesi (sfx_oar), kuyu zili için gerçek zil (sfx_bell).
- **Final**: Bölüm VI bitip ana menüye dönülünce 3 sahnelik kapanış (anıtta buluşma, fenerler, "Son") ve ardından jenerik. Işık paylaştıysan ikinci sahnede o insanlar da fenerlerini kaldırıyor.
- **Görseller**: Prolog 1 (dedenin kolu yorganın altına alındı), Prolog 3 ve Bölüm VI anıt sahnesinde Defne oyundaki karakterle aynı yapıldı. Orijinaller _guncelleme/orijinal_gorseller içinde.
- **ANDROID_KURULUM.md**: Pazartesi için adım adım telefon kurulumu.

---
## v0.14–0.15 — 28.11.2026 (Claude)
- **Kısımlar (Mario gibi)**: Bölüm I artık I-1 / I-2 / I-3. I-2 Gece Zeytinliği (fenerle görünen kalaslar), I-3 Sırtın Yolu (sis kovalaması + yeni büyük ruh). Haritada kısım ilerlemesi. Bölüm, I-3 bitince tamamlanır. (scripts/data/stages_data.gd)
- **İlk 15 dakika ölçümü** (tests/playtest_first15.gd, bot oyuncu):
  - Kontrole geçiş 33 sn → 21 sn (prolog 5 → 3 sahne; okuma 6 sn/sahne varsayımıyla).
  - Aynı anda 3 yazı olan süre 43 sn → 11 sn: hikâye kartı açıkken alt yazı ve bildirim bekletiliyor; kontrol noktasında kart varsa "Kamp feneri yakıldı" bildirimi çıkmıyor; engel uyarısı bölüm başına en fazla 2 kez.
  - Hata düzeltildi: I-3'te yeniden doğunca sis hemen tekrar yakalıyordu.
- **iOS**: Ana Ekrana Ekle ile tam ekran açılması için meta etiketleri eklendi.
- **TEST_REHBERI_PAZARTESI.md**: 3 kişilik test için gözlem formu ve sorular.

---
## v0.21.0 — 01.12.2026 (Claude)
- **I-2 Gece Zeytinliği, Eylül ve Poyraz birlikte (Brothers tarzı)**:
  - **İp**: Poyraz ipi çekince dedenin ağaç sekisine bir kalas iner. Poyraz 9 sn tutar, sonra yorulur ve kalas kaybolur; gerekirse yeniden gönderilir. Sekide 1. emanet var.
  - **Karanlık çalılık**: Fener inikken Poyraz girmez. Fener kalkınca içeri dalar ve dedenin pusulasını getirir (2. emanet).
  - **Kapı**: Poyraz eski kapıyı 5,5 sn tutar, "Koş!" uyarısı çıkar. Kapı Eylül'ün üstüne kapanmaz.
  - Yeni veri alanları: switch `hold`, `needs_lantern`, `done_key`; gate_x olmadan anahtar; ledge `switch`; relic `switch`.
- **I-3 Sırtın Yolu, ritimli kaçış (Rayman tarzı)**:
  - Her uçurumun üstünde kıvılcım yayı var. Arka arkaya alınan kıvılcımlar yükselen pentatonik notalar çalar (Audio.play_note).
  - Sisin hızı kısım kısım artar (3,25 → 3,45 → 3,65) ve "Sis hızlanıyor!" uyarısı çıkar.
  - Domino köprü: 14 birimlik uçurumun üstünde 4 çürük kalas var.
- Kıvılcımlar daha görünür: turuncu hale, koyu kenar, parlak çekirdek.

---
## v0.22.0 — 02.12.2026 (Claude)
- **Yeni ana menü, "Bekçinin defteri"**: Menü artık dedenin açık defteri (Gemini görselleri: defter sayfası, pirinç fener, tahta kalas, mum mühür).
  - Sol sayfa: logo, el yazısı alt başlık, pirinç fener. Fener açılışta yanar, alevi ve ışığı koddan.
  - Sağ sayfa: "Yolculuğa Başla/Devam Et" tahta kalas, mühür üstüne basılır; diğer seçenekler el yazısı satırlar, üstüne gelince kırmızı mürekkep altı çizgi.
  - Görseller: assets/ui/journal/ (yeşil zeminleri temizlendi).
- **Asset düzeltmeleri**:
  - Kare parçacıklar artık yumuşak yuvarlak (bütün CPUParticles2D'ye otomatik).
  - Ruhların arkasındaki sert gri disk yerine yumuşak ışıltı.
  - I-1'de dikenli top (h1_p2) ruhtan uzaklaştırıldı: x 121.5.
  - Ön plandaki ağaç yalnızca Eylül gövdenin arkasındayken yarı saydam oluyor.
