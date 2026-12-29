# Sayfa Arası

Google Books API'sini kullanan, UIKit ile yazılmış bir iOS dijital kütüphane uygulaması.
Kitaplara göz atabilir, arama yapabilir, detaylarını inceleyebilir ve favorilerinizi cihazda saklayabilirsiniz.


## Özellikler

- **Kütüphane:** 2 sütunlu ızgara, kapak + yazar (yazar yoksa "Anonim"), sayfa başına 20 kitapla sonsuz kaydırma, ilk yüklemede ortada ve sonraki sayfalarda altta yükleme göstergesi
- **Arama:** klavye otomatik açılır, 0.5 sn debounce, ızgara + sonsuz kaydırma, alan temizlenince varsayılan liste geri gelir
- **Detay:** başlıkta kitap adı, mevcut en yüksek çözünürlükte kapak, kaydırılabilir açıklama, favori butonu, yükleme göstergesi
- **Favoriler:** küçük kapak + başlık + yazar listesi, kaydırarak silme, tıklayınca detay; cihazda saklanır, liste internetsiz de açılır
- **Profil:** favorilere geçiş, TR/EN dil seçimi, anında uygulanan ve hatırlanan koyu mod
- Tüm metinler **Türkçe ve İngilizce**; açık ve koyu temada okunabilir

## Nasıl Çalıştırılır

### Gereksinimler
- Xcode 27.2+
- iOS 27.2+ (simülatör ya da cihaz)
- Bir Google Books API anahtarı
- [Swinject](https://github.com/Swinject/Swinject) (Swift Package Manager ile, proje açılınca Xcode kendisi indirir)

### Adımlar
1. Repoyu klonlayın:
   ```bash
   git clone https://github.com/elifrayu/SayfaArasi.git
   ```
2. `SayfaArasi.xcodeproj` dosyasını Xcode ile açın.
3. **API anahtarını ekleyin** (aşağıya bakın).
4. Bir simülatör seçip `Cmd + R` ile çalıştırın.

### API Anahtarı
Google Books, anahtarsız isteklerde kota hatası (**429**) döndürebiliyor. Bu yüzden kendi anahtarınızı kullanmanız gerekiyor.

1. [Google Cloud Console](https://console.cloud.google.com/)'da bir proje oluşturun, **Books API**'yi etkinleştirin ve bir API anahtarı oluşturun.
2. Xcode'da **Product → Scheme → Edit Scheme… → Run → Arguments → Environment Variables** bölümüne gidin.
3. Yeni bir değişken ekleyin:

   | Name | Value |
   |---|---|
   | `GOOGLE_BOOKS_API_KEY` | `<anahtarınız>` |

Anahtar koda yazılmıyor; `ProcessInfo` ile ortam değişkeninden okunuyor. Scheme ayarları `xcuserdata` içinde tutulduğu ve bu klasör `.gitignore`'da olduğu için anahtar repoya hiçbir zaman girmiyor.

## Mimari

**MVVM + Coordinator + Repository** pattern'leri, dört katmanda:

```
SayfaArasi/
├── App/        SceneDelegate, AppCoordinator (navigasyon), DIManager (ortak nesnelerin kaydı)
├── Domain/     Book modeli ve protokoller: BookRepository, FavoritesStore, SettingsStore
├── Data/       Endpoint, APIClient, ImageLoader, DTO'lar, GoogleBooksRepository,
│               UserDefaultsFavoritesStore, UserDefaultsSettingsStore
├── Features/   Library, Search, BookDetail, Favorites, Profile (ViewController + ViewModel)
└── Shared/     Ortak hücreler ve view'lar, Localization, tema (renk ve yazı tipleri)
```

**Bağımlılık yönü:** Features → Domain ← Data. ViewModel'ler sadece Domain'deki protokolleri tanır; somut sınıflar `DIManager`'da kaydedilir, `AppCoordinator` bunları alıp init üzerinden enjekte eder.

**Veri akışı:**
```
ViewController → ViewModel → Repository → APIClient (Endpoint) →  Google Books
ViewController ← render(state) ← ViewModel ← [Book] ← toDomain() ← DTO ← JSON
```

**Haberleşme:**
- Aşağı doğru doğrudan çağrı (Coordinator → VC → ViewModel → Repository)
- Yukarı doğru closure: ViewModel `onStateChange` ile VC'ye durum bildirir; VC `onBookSelected` gibi closure'larla kullanıcı aksiyonlarını Coordinator'a iletir
- Tüm closure'larda retain cycle'a karşı `[weak self]`

## Önemli Kararlar

- **Storyboard'suz UIKit:** Tüm arayüz kodla ve Auto Layout ile kuruldu (storyboard sadece launch screen için var).
- **Dependency Injection (Swinject):** Ortak nesneler (repository, API client, store'lar, `ImageLoader`) `DIManager`'da `.container` kapsamıyla kaydediliyor, yani bir kere oluşup paylaşılıyor. `DIManager`'ı sadece `AppCoordinator` kullanıyor; ekranlar ve ViewModel'ler bağımlılıklarını init ile aldığı için neye ihtiyaç duydukları açıkça görünüyor. Swinject projedeki tek üçüncü parti bağımlılık.
- **Görsel önbelleği:** Kapakları tek bir `ImageLoader` indiriyor. Önce `NSCache`'e bakıyor, görsel yoksa indirip saklıyor. Tüm ekranlar aynı örneği kullandığı için Kütüphane'de inen kapak Favoriler'de yeniden indirilmiyor. `NSCache` bellek azaldığında içeriğini kendisi boşaltabildiği için tercih edildi.
- **DTO → Domain dönüşümü:** API'nin şekli uygulamaya sızmıyor. `toDomain()` içinde nil değerler varsayılanlarla dolduruluyor, `http` kapak linkleri ATS gereği `https`'e çevriliyor, açıklamadaki HTML etiketleri temizleniyor ve hiyerarşik kategoriler (`Fiction / Literary`) ana kategoriye indirgeniyor.
- **State tabanlı UI:** Her ViewModel'in bir `State` enum'u var; VC tek bir `render(_:)` fonksiyonunda tüm durumları çiziyor.
- **Kapak çözünürlüğü:** Listede performans için küçük kapak (`thumbnail`), detayda mevcut en büyük kapak kullanılıyor. Google bazı kitaplarda büyük görsel yerine sayfanın yatay bir parçasını döndürdüğü için en-boy oranı kontrol ediliyor; görsel dikey değilse küçük kapağa geri dönülüyor.
- **Hücre yeniden kullanımı:** Hızlı kaydırmada yanlış kapağın yanlış hücreye düşmemesi için `prepareForReuse`'da indirme iptal ediliyor ve görsel gelince URL hâlâ geçerli mi diye kontrol ediliyor.
- **Sonsuz kaydırma:** Son hücre görünmeden `willDisplay` ile bir sonraki sayfa isteniyor. Bir guard eş zamanlı istekleri engelliyor, `defer` hata durumunda bile kilidi açıyor; 20'den az sonuç son sayfa demek.
- **Arama debounce'u:** Her harfte önceki `Task` iptal edilip 0.5 sn bekleyen yenisi başlatılıyor. Geç gelen eski sonuçların yenilerin üzerine yazılmaması için hem istekten önce hem sonra iptal kontrolü yapılıyor.
- **Kalıcılık:** `Book` `Codable`; favoriler JSON olarak `UserDefaults`'ta saklanıyor. Tek bir `FavoritesStore` örneği Detay, Profil ve Favoriler ekranlarına enjekte edildiği için tüm ekranlar aynı veriyi görüyor.
- **Uygulama içi dil değişimi:** iOS normalde sistem dilini kullanır. Seçilen dilin `.lproj` paketi `Localization` yardımcısıyla yüklenip çeviriler oradan okunuyor. Dil değişince Coordinator ekranları yeniden kuruyor, kullanıcıyı Profil sekmesinde tutuyor ve geçişi crossfade ile yumuşatıyor.
- **Tema:** `window.overrideUserInterfaceStyle` ile pencere seviyesinde uygulanıyor; renkler dinamik `UIColor` olduğu için tüm ekranlar kendiliğinden güncelleniyor.

## Bonuslar

- Hata durumları ve **"Tekrar dene"** butonu (Kütüphane, Arama, Detay) ve favoriler için boş durum ekranı
- Detayda ek bilgiler (yayıncı, yayın tarihi, sayfa sayısı, kategori) ve açıklamada HTML temizliği
- Detaydaki buton favoriyse **"Favoriden Çıkar"** olarak değişiyor
- Kütüphanede **pull to refresh**

## Bilinen Sorunlar ve İyileştirmeler

- **API anahtarı:** Ortam değişkeni sadece uygulama Xcode'dan çalıştırıldığında okunuyor; cihazda doğrudan açıldığında anahtarsız istek atılıyor.
- **Görsel önbelleği sadece bellekte:** Uygulama kapanınca boşalıyor. Sonraki adım disk önbelleği.
- **Favoriden açılan detay:** Kitap bilgisi cihazda kayıtlı olsa da Detay her zaman API'den yüklüyor, bu yüzden internetsiz açılmıyor. Önce kayıtlı kitap gösterilip ardından güncellenebilir.
- **Sonraki sayfa hatası:** Kaydırırken bir sayfa yüklenemezse kullanıcıya bilgi verilmiyor. Listenin altına "Tekrar dene" eklenebilir.
- **Dil değişimi:** Ekranlar yeniden kurulduğu için Kütüphane'deki kaydırma konumu ve yüklenmiş sayfalar sıfırlanıyor.
- **Testler:** Henüz birim test yok. Mimari protokoller ve DI sayesinde ViewModel'ler mock repository ile test edilmeye hazır.
