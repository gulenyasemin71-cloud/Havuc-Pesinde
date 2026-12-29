# Havuç Peşinde — dağ, mağara ve su parkurları

Godot'ta project.godot dosyasını açıp F5'e bas. Seçim ekranında oyun adı, 1, 2, 3 numaralı yuvarlaklar ve görünür Ayarlar düğmesi bulunur. Ayarlar düğmesi ses düzeyi, tam ekran ve hareket azaltma seçeneklerini açar. İlk açılışta yalnızca 1 renklidir. 1 tamamlanınca 2, 2 tamamlanınca 3 renklenir ve açılır. Önceki bölümü tamamlamadan sıradaki bölüm başlatılamaz. Kilitli yuvarlaklar fare tıklamasını yok sayar. Sadece bir bölüme girmek ya da yeterli havuç puanına sahip olmak kilit açmaz; geçerli çıkışla bitirmek gerekir. Eski kayıtlardaki havuç toplamları korunur fakat tamamlandı bilgisi olmayan kayıtlar yeni seviyeleri açmaz. Bölüm sonundaki düğme ilk iki gün Devam, finalde Tamam olarak görünür. Seçim ekranındayken ESC ayarları açar veya kapatır. F6, editörde açık olan bölümü doğrudan test eder.

## Yeni bölüm yapısı

Aşırı uzun düz parkurlar kaldırıldı. Bölümler artık daha kısa; yukarı tırmanma, yer altına inme ve kayadan kayaya zıplama üzerine kurulu.

| Gün | Yatay uzunluk | Düşman | Havuç / hedef | Ana geçişler |
| --- | ---: | ---: | ---: | --- |
| 1 | 3.456 px | 3 | 8 / 6 | Küçük tepe, kısa mağara, 384 px su ve tek sıçramalık yarık |
| 2 | 5.120 px | 5 | 13 / 10 | Yüksek sırt, geniş mağara, 512 px su, kaya basamaklı yarık |
| 3 | 7.168 px | 8 | 18 / 14 | Üst yollar, uzun inişler ve iki mağara, 640 px su, dar basamaklı derin yarık |

Üst yollarda ve mağaralarda yaratıklar vardır. İkinci ve üçüncü günün zirvelerinde de dikenler bulunur. Mağaralar yalnızca bir arka plan resmi değildir: taş tavanları ve alt geçitleri çarpışmalı zeminle oluşturulmuştur.

Su genişlikleri tek sıçramadan uzundur. Suların üzerinde aralıklı kaya basamakları bulunur; her birine çift zıplamayla ulaşılabilir. Üçüncü günün bazı kayaları daha dardır. Derin yarıklarda düşmek lav temasına ve yeniden doğmaya yol açar.

Her güne açık zemin üstünde alternatif bir platform yolu eklendi. İlk gün daha geniş ve alçak, ikinci gün daha aralıklı, üçüncü gün daha dar ve iniş-çıkışlıdır. Bu yollar su üstündeki basamaklara ek olarak Platforms düğümünde düzenlenebilir. Zorunlu merdiven sıraları azaltıldı; koşu, düşüş ve yeniden zıplama bölümleri dönüşümlüdür.

Üç ayrı konsept kullanılır: ilk gün yeşil orman ve toprak, ikinci gün kayalık dağ panoraması ve gri taş zemin, üçüncü gün buzlu mağara panoraması ve karlı mavi kaya zeminleri. Tema değişikliği platformların konumlarını veya seviye kilitlerini değiştirmez. LevelTheme.gd, çimenli zeminleri, taş tavanları, suyu ve platformları günün paletine uyarlar.

## Oynanış

A/D: hareket. Boşluk: zıplama; havadayken bir kez daha basmak çift zıplama yapar. Üçüncü bir hava zıplaması yoktur. ESC veya sağ alttaki düğme: mola.
Sansarın üst gövdesinin herhangi bir bölümüne iki ayrı kez inmek düşmanı yener. Yandan/alttan temas tavşanı öldürür. Su/lav teması hem tavşanı hem düşmanı öldürür.
Bir günlük havuç hedefini tamamlayıp mağaraya ulaşınca kısa hikâye ekranı açılır. Son günün çıkışında kullanıcının orijinal tebrikler.ogv videosu yeniden oynatılır; ardından “Bütün havuçları topladınız / Tavşan artık güvende” final mesajı gelir. Ana menüye dönünce sonraki gün açılmış olur. İlerleme, kiler ve ayarlar otomatik kaydedilir.

## Editörde düzenlemek

Scenes/Levels içindeki Level_01.tscn, Level_02.tscn ve Level_03.tscn bağımsız ve düzenlenebilir sahnelerdir.

- Level/Ground: çimenli basamaklar, zirveler ve mağara zeminleri.
- Level/Roof: çarpışmalı taş mağara tavanları.
- Level/Lava: su ve lavın görsel karoları. Bu katman fiziksel bir duvar oluşturmaz.
- Level/Traps: dikenler.
- Platforms: suların ve yarıkların üzerindeki tek yönlü kaya basamakları.
- Hazards: su/lav temas alanları; genişliği ve yüzey yüksekliği görsel çukurla eşleşir.
- BiomeDecor: mağaraların koyu taş arka planı. Eklenen üçgen dağ çizimleri kaldırıldı.
- Level/SpawnPoint: yeniden doğma noktası.
- Player/Camera2D: hem yatay hem dikey kamera sınırları.
- Coins, Sansar düğümleri ve LevelFinishDoor: havuçlar, yaratıklar ve çıkış.

Kamera zirvelere ve mağaralara dikey olarak ulaşır. ForestPanorama arka planı bu kamera hareketinde ekranı doldurur. Oyuncunun mevcut düşme sınırını değiştirmeden mağara zeminleri güvenli yüksekliğe yerleştirilmiştir.

Temel Player, Enemy, GameManager ve LevelFinishDoor dosyaları korunmuştur. DoubleJumpPlayer.gd orijinal player.gd dosyasından miras alarak çift zıplamayı ekler; LevelCompleteVideo.gd ve video dosyasının kendisi değiştirilmemiştir. Yeni düzen, düzenlenebilir sahneler, ayrı Terrain/Hazards karoları, BiomeDecor ve önceki ek davranış dosyalarıyla sağlanır.

## Testler

```sh
Godot --headless --path . --fixed-fps 60 --script res://Tests/headless_adventure.gd
Godot --headless --path . --fixed-fps 60 --script res://Tests/headless_double_jump.gd
Godot --headless --path . --fixed-fps 60 --script res://Tests/headless_routes.gd
Godot --headless --path . --fixed-fps 60 --script res://Tests/headless_body_and_liquids.gd
Godot --headless --path . --fixed-fps 60 --script res://Tests/headless_patrols.gd
```

Adventure menü/hikâye/kayıt akışını denetler. Routes, düşman hasarı kapalıyken gerçek oyuncu fiziğiyle bütün tırmanışları, mağaraları ve kayadan kayaya sıçramaları baştan sona geçer; aynı rotada yeterli havucun toplanabildiğini de kontrol eder. Body and liquids iki vuruş ve su/lav temasını, Patrols ise bütün yaratıkların güvenli devriyesini denetler.
Data/level_routes.json bu kontrollerin rota verisidir; oynanabilir haritalar sahnelerdeki TileMapLayer ve Platforms düğümleridir.

## Tema görselleri

İkinci ve üçüncü gün için yerleşik görsel oluşturma aracıyla özgün panoramalar üretildi. Eski kullanıcı görselleri silinmedi.
Yeni dosyalar Assets/Textures/alpine-mountain-day2.png ve Assets/Textures/frozen-grotto-day3.png içindedir. Üretim yöntemi, tam dosya yolları ve kullanılan istemlerin tamamı Assets/Textures/themes-generation.json dosyasında bulunur.
Ayarlar düğmesi, ses sürgüsü, kilitlerin korunması ve tema/malzeme ayrımı Tests/headless_themes_settings.gd ile doğrulanır.
