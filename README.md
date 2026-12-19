# ATLAS — Denizcilerin Sosyal Ağı

ATLAS, denizcileri, tekne sahiplerini ve deniz tutkunlarını bir araya getirmeyi hedefleyen mobil öncelikli bir sosyal ağdır.

## Mevcut prototip
- Mobil uyumlu sosyal akış ve örnek gönderiler
- Gönderi oluşturma, kategori seçimi ve kategori filtreleme
- Beğeni etkileşimi; giriş yapılmış ve veritabanı kurulmuş hesaplarda beğenileri Supabase'e kaydetme
- Yorum arayüzü; sunucu gönderilerinde Supabase'e kaydetme, yerel örneklerde cihaz içi saklama
- Gönderileri kaydetme/kaydedilenler ekranı; Supabase ve yerel cihaz desteği
- Son 50 yerel gönderiyi aynı cihaz/tarayıcıda saklama ve Web Share API / pano üzerinden paylaşım
- Keşfet, Yakınımda, Mesajlar ve Profil ekranları
- Supabase tabanlı birebir ve grup sohbeti oluşturma, mesaj geçmişi ve Realtime mesaj güncellemeleri (şema kurulumundan sonra)
- Denizcilik ilgi alanları
- 25 km varsayılan keşif mesafesi yaklaşımı
- Marina/bölge bazlı görünürlük metni
- PWA manifesti, uygulama ikonu ve çevrimdışı uygulama kabuğu

## Dosyalar
- `supabase/storage.sql`: Gönderi fotoğraf/video ve profil fotoğrafı bucket'ları ile yükleme politikaları
- `supabase/moderation.sql`: Engelleme ve gönderi şikâyeti altyapısı
- `supabase/migrations/`: Takip kimliği güvenliği ve destek tabloları için ek migration'lar
- `index.html`: Uygulama arayüzü ve istemci etkileşimleri
- `manifest.webmanifest`: Ana ekrana eklenebilir uygulama tanımı
- `sw.js`: Temel statik dosya önbelleği
- `atlas-icon.svg`: ATLAS uygulama ikonu

## Yerelde çalıştırma
Basit prototip `index.html` dosyasıyla açılabilir. PWA ve Service Worker özelliklerini test etmek için HTTPS üzerinden veya localhost üzerinde sunulmalıdır.

## Yayınlama
GitHub Pages gibi HTTPS sağlayan statik bir barındırma üzerinde yayınlandığında tarayıcı destekliyorsa ana ekrana ekleme ve önbellek özellikleri kullanılabilir.

## Geliştirme durumu
- E-posta kayıt/giriş, parola sıfırlama ve profil düzenleme arayüzü hazır.
- Supabase bağlantı ayarları `supabase-config.js` içinde; gerçek üyelik ve sosyal özelliklerin çalışması için `supabase/schema.sql`, `supabase/moderation.sql` ve `supabase/storage.sql` dosyalarının Supabase SQL Editor'de başarıyla uygulanması gerekir.
- Sunucu akışı, gönderi oluşturma, beğeni ve yorum işlemleri Supabase istemcisine bağlandı. Veritabanı kurulmadıysa demo/yerel deneyim devam eder.
- GitHub Actions, uygulama dosyalarını ve satır içi JavaScript sözdizimini doğrular.

## Yol haritası
1. Fotoğraf/video depolama ve gönderi medyası
2. Takip etme/istek kabulü ve kullanıcı keşfi
3. Grup sohbeti üye yönetimi, mesaj bildirimleri ve sohbet güvenlik testleri
4. Marina dizini, harita ve güvenli konum görünürlüğü
5. Moderasyon yönetici paneli, gelişmiş engelleme filtreleri ve gizlilik ayarları

## Önemli sınırlar
Yerel gönderi ve yorum saklama yalnızca aynı cihaz ve tarayıcıda çalışır; kullanıcılar arasında senkronizasyon sağlamaz. Bu sürüm ön yüz prototipidir. Gerçek kullanıcı hesapları, sunucu tarafında veri saklama, grup sohbetleri, mesaj bildirimleri ve canlı konum özellikleri henüz tamamlanmamıştır. Service Worker yalnızca uygulama kabuğunu önbelleğe alır; çevrimdışı gönderi senkronizasyonu sağlamaz.

## Backend foundation (Supabase)
- Public post-media bucket setup and owner-folder upload/update/delete policies: `supabase/storage.sql`.
- Initial PostgreSQL schema: `supabase/schema.sql`
- Includes profiles, posts, follows, likes, comments, conversations, messages and notifications.
- Row Level Security is enabled with starter policies.
- The browser client configuration is present in `supabase-config.js` (Project URL + public publishable key).
- The SQL in `supabase/schema.sql` must still be executed in the Supabase SQL Editor; the connection is not live until the schema is installed and tested.
- Do not place a service-role key or secret key in browser code.

The schema is a starting point and needs security review and integration testing before public production use. In particular, private-profile visibility, moderation/reporting, media storage policies, group membership management and notification creation need further implementation.

## Supabase kurulumu
Türkçe adım adım kurulum: [SUPABASE_SETUP_TR.md](./SUPABASE_SETUP_TR.md).

Güncel şema; profil, gönderi, takip, beğeni, yorum, konuşma, konuşma üyeliği, mesaj ve bildirim tablolarını içerir. Konuşma güvenlik yardımcıları ve konuşmayı başlatan kişiyi otomatik üye yapan tetikleyici şemaya eklendi.

**Durum:** Supabase projesinin URL ve public publishable key bilgileri `supabase-config.js` dosyasına eklendi. Kullanıcı kayıt/giriş ve profil arayüzü istemciye bağlandı. Ancak `supabase/schema.sql` henüz Supabase SQL Editor'de başarıyla çalıştırılıp doğrulanmadı; bu nedenle canlı veritabanı işlemleri ve cihazlar arası sosyal akış henüz kullanıma hazır değildir.
