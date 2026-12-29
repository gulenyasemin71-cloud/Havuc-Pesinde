# Havuç Peşinde

Pofuduk'un kış hazırlığına yardım et! Havuç Peşinde, ormandan kayalık dağlara ve buzlu mağaralara uzanan, hikâye ile birbirine bağlanan bir 2D platform oyunudur.

**Geliştiren:** Yasemin Gülen  
**Tür:** 2D platform, macera  
**Dil:** Türkçe  
**Oyun motoru:** Godot 4.7.2, GDScript

![Havuç Peşinde ana ekranı](Docs/Screenshots/menu.png)

## Oyna ve Teslim

- [Tarayıcıda oyna](https://yasemingulen.itch.io/havuc-pesinde)
- [PFG Platform Games jam teslimi](https://itch.io/jam/pfg-platform-games/rate/5810556)

## Proje Hakkında

Kış yaklaşırken Pofuduk'un yalnızca bugünkü yemeğini değil, sonraki günlerde ihtiyaç duyacağı havuçları da toplaması gerekir. Oyuncu önce kısa bir eğitim parkurunda kontrolleri öğrenir; ardından orman, dağ ve buzlu mağara bölümlerini sırayla tamamlar. Her hikâye bölümünün sonunda kış hazırlığını ilerleten kısa bir anlatı gösterilir.

Proje, derste kullanılan 2D Platformer Starter Kit temel alınarak geliştirilmiştir. Temel hareket ve düşman sınıfları korunmuş; eğitim, çift zıplama, düşmana üstten vurma, bölüm kilitleri, kayıt, hikâye ekranları ve ayrı ses kontrolleri eklenmiştir.

## Oynanış

Hareket et, platformlar arasında zıpla, havuçları topla ve bölüm sonundaki yuvaya ulaş. Dikenlere, suya, ateşe ve düşmanların yanlarına temas etmek oyuncuyu yeniden başlatır. Düşmanın gövdesinin üstüne iki ayrı iniş yapmak düşmanı ortadan kaldırır.

Hikâye bölümlerinden çıkabilmek için yeterli havuç toplanmalıdır. Tamamlanmamış bir bölüm, sonraki bölümü açmaz. Eğitimde açıklamalar engellerden önce gösterilir ve oyun açıklama okunurken durur.

## Kontroller

| Girdi | İşlev |
| --- | --- |
| A / D | Sola / sağa yürü |
| Boşluk | Zıpla |
| Havadayken yeniden Boşluk | Çift zıpla |
| Düşmanın üzerine iniş | Üstten vur; iki vuruşta yen |
| Esc veya Ⅱ | Oyunu duraklat / devam et |
| Fare | Menüleri ve ses ayarlarını kullan |

## Bölümler ve İlerleme

| Menüdeki bölüm | İçerik | Gerekli havuç |
| --- | --- | --- |
| 1. Eğitim Bölümü | Hareket, diken, düşman üzerinden geçme, çift zıplama, iki vuruş ve su alıştırmaları | Alıştırmaları tamamla |
| 2. Orman | İlk kış hazırlığı; daha kolay parkur | 6 |
| 3. Dağ | Kayalık platformlar, daha uzun ve zor parkur | 10 |
| 4. Buzlu Mağara | Soğuk tema ve en zor parkur | 14 |

Eğitimden sonra üç hikâye günü başlar. Menüdeki bölüm numaraları ile hikâyedeki gün numaraları bu nedenle farklıdır. Bölüm ilerlemesi, en iyi havuç miktarları ve ses ayarları Godot'un `user://winter_journey.cfg` dosyasına kaydedilir.

## Özellikler

- Kısa, uygulamalı eğitim bölümü.
- Üç farklı ortamda giderek zorlaşan hikâye bölümleri.
- Çift zıplama, yüksek ve alçak yollar, mağara geçişleri ve su üstündeki taşlar.
- Gövdenin üstüne iki ayrı iniş ile yenilen sansar düşmanlar.
- Bölüm tamamlama koşulları ve sırayla açılan bölüm seçimi.
- Hikâye geçişleri ve korunmuş final videosu.
- Duraklatma menüsü, ayrı müzik ve efekt sesi ayarları.
- Özgün, döngü halinde çalan arka plan müziği.
- Ölüm, zıplama ve havuç toplama için işitsel geri bildirim.

## Ekran Görüntüleri

### Eğitim

![Engel öncesinde oyunu durduran eğitim açıklaması](Docs/Screenshots/tutorial.png)

### Orman

![Orman bölümündeki platformlar ve havuçlar](Docs/Screenshots/level-1.png)

### Dağ

![Dağ bölümünün kayalık ortamı](Docs/Screenshots/level-2.png)

### Buzlu Mağara

![Buzlu mağara bölümünün soğuk renkleri](Docs/Screenshots/level-3.png)

## Kurulum ve Çalıştırma

1. [Godot 4.7.2 standart sürümünü](https://godotengine.org/download/archive/4.7.2-stable/) kur. .NET sürümü gerekli değildir.
2. Depoyu indir veya klonla.
3. Godot Project Manager içinde **Import** ile kökteki `project.godot` dosyasını seç.
4. Kaynakların içe aktarılmasını bekle.
5. **F5** ile ana menüden oyunu başlat. Tek bir bölüm sahnesini doğrudan çalıştırmak normal bölüm seçimi akışını atlar.

Kayıt dosyası proje klasörüne eklenmez; her bilgisayarda yerel olarak oluşturulur. Önceden oynanmış bir bilgisayarda temiz başlangıç için uygulama kapalıyken bu kullanıcı kayıt dosyası kaldırılabilir.

### Tarayıcı Sürümü

`export_presets.cfg` içindeki Web önayarı, tek iş parçacığı ve Compatibility çizicisini kullanır. Godot'un aynı sürüme ait dışa aktarma şablonları kurulduktan sonra Web önayarından `index.html` dışa aktarılabilir. Oluşan HTML, JavaScript, WASM ve PCK dosyaları aynı klasörde tutulmalıdır. Tarayıcı sürümü bir HTTP sunucusu üzerinden açılır; `index.html` dosyasına çift tıklamak yeterli değildir.

## Teknik Yapı

```text
Scenes/
  Interface/       Ana menü ve hikâye ekranları
  Levels/          Eğitim ve üç hikâye bölümü
  Prefabs/         Oyuncu, düşman, havuç ve çıkış sahneleri
  Managers/        Ses ve sahne geçişleri
Scripts/           Oyun davranışları
Assets/            Görsel, font, ses ve final videosu
Data/              Bölüm parkuru verileri
Tests/             Godot ile çalıştırılan kontrol senaryoları
Docs/Screenshots/  Oyundan gerçek ekran görüntüleri
```

- `AdventureFlow.gd`: bölüm açılışları, kayıt, hikâye ilerlemesi ve ses ayarları.
- `TutorialController.gd`: açıklama duraklamaları ve eğitim alıştırmaları.
- `DoubleJumpPlayer.gd`: temel oyuncu sınıfından türetilen çift zıplama.
- `EnemyStomp.gd`: üstten vuruş kontrolü, sekme ve iki vuruşta yenilme.
- `StoryDoor.gd`: havuç koşulu, bölüm bitişi ve final videosu.
- `GameAudio.gd`: müzik döngüsü ve ayrı müzik / efekt kanalları.
- `AdventureUI.gd`: ortak menü öğeleri ve ses kontrolleri.
- `ForestPanorama.gd` ve `LevelTheme.gd`: arka plan devamlılığı ve bölüm temaları.

## Testler

Godot çalıştırılabilir dosyası sistem yolundaysa örnek komutlar:

```sh
godot --headless --path . --script res://Tests/headless_tutorial.gd
godot --headless --path . --script res://Tests/headless_audio.gd
godot --headless --path . --script res://Tests/headless_adventure.gd
```

Bu kontroller eğitim akışını, bölüm kilitlerini, iki vuruşta düşman yenilmesini, kayıtları, ses tetiklerini ve final akışını sınar. Bunlar elle yapılan oynanış testinin yerine geçmez.

## Teknolojiler

Godot 4.7.2, GDScript, TileMapLayer, CharacterBody2D, Area2D, AudioStreamPlayer ve ConfigFile kullanılmıştır. Web sürümü WebAssembly ve WebGL 2.0 üzerinden çalışır. Dokunmatik kontrol bulunmaz; klavye kullanılır.

## Kaynaklar ve Krediler

Ayrıntılı kaynaklar ve kullanım bilgileri [CREDITS.md](CREDITS.md) içindedir. Başlangıç paketinin mevcut [MIT lisans metni](LICENSE) korunmuştur. Font, görseller, müzik ve diğer dış kaynakların kendi kullanım koşulları geçerlidir.
