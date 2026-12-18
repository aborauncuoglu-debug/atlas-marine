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
- Copy `.env.example` to your deployment environment and supply the Supabase project URL and anon/publishable key.
- Run the SQL in the Supabase SQL Editor before connecting the frontend.
- Do not place a service-role key in browser code.

The schema is a starting point and needs security review and integration testing before public production use. In particular, private-profile visibility, moderation/reporting, media storage policies, group membership management and notification creation need further implementation.

## Supabase kurulumu
Türkçe adım adım kurulum: [SUPABASE_SETUP_TR.md](./SUPABASE_SETUP_TR.md).

Güncel şema; profil, gönderi, takip, beğeni, yorum, konuşma, konuşma üyeliği, mesaj ve bildirim tablolarını içerir. Konuşma güvenlik yardımcıları ve konuşmayı başlatan kişiyi otomatik üye yapan tetikleyici şemaya eklendi.

**Durum:** Veritabanı şeması depoda hazırdır; ancak bir Supabase projesi ve gerçek istemci anahtarları bağlanmış değildir. Bu nedenle gerçek üyelik, cihazlar arası kalıcı sosyal akış ve canlı mesajlaşma henüz etkin değildir.
