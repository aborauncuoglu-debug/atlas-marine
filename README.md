# ATLAS — Denizcilerin Sosyal Ağı

ATLAS, denizcileri, tekne sahiplerini ve deniz tutkunlarını bir araya getirmeyi hedefleyen mobil öncelikli bir sosyal ağdır.

## Mevcut prototip
- Mobil uyumlu sosyal akış ve örnek gönderiler
- Gönderi oluşturma, kategori seçimi ve kategori filtreleme
- Beğeni etkileşimi; son 50 yerel gönderiyi aynı cihaz/tarayıcıda saklama
- Yerel yorumlar ve Web Share API / pano üzerinden paylaşım
- Keşfet, Yakınımda, Mesajlar ve Profil ekranları
- Denizcilik ilgi alanları
- 25 km varsayılan keşif mesafesi yaklaşımı
- Marina/bölge bazlı görünürlük metni
- PWA manifesti, uygulama ikonu ve çevrimdışı uygulama kabuğu

## Dosyalar
- `index.html`: Uygulama arayüzü ve istemci etkileşimleri
- `manifest.webmanifest`: Ana ekrana eklenebilir uygulama tanımı
- `sw.js`: Temel statik dosya önbelleği
- `atlas-icon.svg`: ATLAS uygulama ikonu

## Yerelde çalıştırma
Basit prototip `index.html` dosyasıyla açılabilir. PWA ve Service Worker özelliklerini test etmek için HTTPS üzerinden veya localhost üzerinde sunulmalıdır.

## Yayınlama
GitHub Pages gibi HTTPS sağlayan statik bir barındırma üzerinde yayınlandığında tarayıcı destekliyorsa ana ekrana ekleme ve önbellek özellikleri kullanılabilir.

## Yol haritası
1. Üyelik, oturum açma ve kullanıcı profilleri
2. Sunucu/veritabanı ile kalıcı gönderiler
3. Fotoğraf ve video yükleme/depolama
4. Takip sistemi, yorumlar, kaydetme ve bildirimler
5. Birebir ve grup mesajlaşması
6. Harita, marina dizini ve konum izinleri
7. Gizlilik, raporlama ve moderasyon

## Önemli sınırlar
Yerel gönderi ve yorum saklama yalnızca aynı cihaz ve tarayıcıda çalışır; kullanıcılar arasında senkronizasyon sağlamaz. Bu sürüm ön yüz prototipidir. Gerçek kullanıcı hesapları, sunucu tarafında veri saklama, gerçek zamanlı mesajlaşma, medya depolama ve canlı konum özellikleri henüz bağlı değildir. Service Worker yalnızca uygulama kabuğunu önbelleğe alır; çevrimdışı gönderi senkronizasyonu sağlamaz.

## Backend foundation (Supabase)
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
