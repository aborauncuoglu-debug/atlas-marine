# ATLAS — Denizcilerin Sosyal Ağı

ATLAS, denizcileri, tekne sahiplerini ve deniz tutkunlarını bir araya getirmeyi hedefleyen mobil öncelikli bir sosyal ağdır.

## Mevcut prototip
- Mobil uyumlu sosyal akış; yeni kurulumda gerçek kullanıcı içeriği gelene kadar boş akış durumu
- Gönderi oluşturma, kategori seçimi ve kategori filtreleme
- Beğeni, yorum, kaydetme ve paylaşma etkileşimleri
- Son 50 yerel gönderiyi aynı cihaz/tarayıcıda saklama
- Keşfet, Yakınımda, Mesajlar ve Profil ekranları
- Onaylı marina, tekne servisi, yakıt, ekipman, restoran/kafe ve deniz turizmi işletme rehberi; üye önerileri moderasyon kuyruğuna alınır
- Kişisel davet bağlantıları/kodları ve davet üzerinden gerçekleşen kayıtların takibi
- Supabase tabanlı birebir ve grup sohbeti, mesaj geçmişi ve Realtime güncellemeleri (veritabanı kurulumundan sonra)
- Profil düzenleme ve profil fotoğrafı yükleme
- 24 saatlik fotoğraf/video hikâyeleri; private bucket ve imzalı medya bağlantıları
- Kısa dikey video Reels akışı; video gönderileri tek ekranda keşfedilebilir
- Düzenlenebilir denizcilik ilgi alanları, gizli profil seçeneği, 25 km varsayılan keşif mesafesi ve marina/bölge bazlı görünürlük yaklaşımı
- PWA manifesti, uygulama ikonu ve çevrimdışı uygulama kabuğu

## Dosyalar
- `supabase/schema.sql`: temel veritabanı şeması
- `supabase/moderation.sql`: engelleme, şikâyet ve RLS tabanlı erişim kontrolleri
- `supabase/storage.sql`: gönderi medyası ve profil fotoğrafı depolama politikaları
- `supabase/migrations/20261219_follow_identity_guard.sql`: takip kimliklerinin değiştirilmesini önleyen ek koruma
- `supabase/migrations/20261219_admin_privacy_controls.sql`: özel profil/gönderi RLS kuralları ve rol tabanlı moderasyon erişimi
- `supabase/migrations/20261219_server_notifications.sql`: takip, beğeni, yorum ve mesaj bildirimlerinin sunucu tarafında güvenli üretimi
- `supabase/migrations/20261219_stories_24h.sql`: 24 saatlik hikâyeler, takipçi/gizli profil erişim kuralları ve private medya bucket'ı
- `supabase/migrations/20261219_group_member_management.sql`: grup kurucusunun üye çıkarması ve üyelerin gruptan ayrılması için RLS kuralları
- `supabase/migrations/20261219_business_directory.sql`: marina, tekne servisi, yakıt, ekipman, restoran/kafe, deniz turizmi ve eğlence/etkinlik işletmeleri için onaylı rehber
- `supabase/migrations/20261219_function_privileges_and_story_block_guard.sql`: güvenlik yardımcılarının çağrı izinleri ve hikâyelerde engelleme kontrolü
- `supabase/migrations/20261219_move_atlas_security_helpers_to_private_schema.sql`: SECURITY DEFINER yardımcılarını API'ye açık olmayan private şemaya taşıma
- `supabase/migrations/20261219_authenticated_data_api_grants.sql`: RLS ile birlikte çalışacak minimum authenticated Data API tablo izinleri
- `supabase/migrations/20261219_revoke_story_update_privilege.sql`: hikâye kayıtlarının oluşturulduktan sonra değiştirilememesi
- `supabase/migrations/20261219_rls_performance_policy_cleanup.sql`: RLS sorgularında auth kontrolü performans iyileştirmeleri
- `supabase/migrations/20261219_atlas_invite_links_and_signup_tracking.sql`: davet bağlantıları ve davet üzerinden kayıt takibi
- `supabase/migrations/20261219_business_entertainment_category.sql`: yerel eğlence ve etkinlik kategorisi
- `supabase/migrations/20261219_missing_foreign_key_indexes.sql`: performans danışmanında belirlenen yabancı anahtar indeksleri
- `index.html`: uygulama arayüzü ve istemci etkileşimleri
- `manifest.webmanifest`: ana ekrana eklenebilir uygulama tanımı
- `sw.js`: temel statik dosya önbelleği

## Yerelde çalıştırma
Basit prototip `index.html` dosyasıyla açılabilir. PWA ve Service Worker özelliklerini test etmek için HTTPS veya localhost üzerinde sunulmalıdır.

## Sürüm notu
- 19 Aralık 2026: Tarayıcı istemcisi için Supabase JS sürümü sabitlendi, statik önbellek sürümü v52'ye yükseltildi ve yayın doğrulaması güçlendirildi.

## Yayınlama
GitHub Pages gibi HTTPS sağlayan statik bir barındırma üzerinde yayınlandığında tarayıcı destekliyorsa ana ekrana ekleme ve önbellek özellikleri kullanılabilir.

## Geliştirme durumu
- E-posta kayıt/giriş, parola sıfırlama ve profil düzenleme arayüzü hazır.
- Sunucu akışı, gönderi oluşturma, beğeni ve yorum işlemleri Supabase istemcisine bağlandı.
- Supabase temel şeması ve güvenlik/özellik migration'ları canlı ATLAS projesine uygulanmıştır; 17 tabloda RLS etkindir. Son migration listesinin canlı projeyle tekrar karşılaştırılması yayın öncesi kontrol maddesidir. Gerçek kullanıcılarla uçtan uca testler sürmektedir.
- GitHub Actions; gerekli uygulama dosyalarını, özellik işaretlerini, sürüm eşleşmesini, istemci SDK sürümünü, public anahtar kullanımını ve satır içi JavaScript sözdizimini doğrular.

## Kurulum
Türkçe adım adım kurulum: [SUPABASE_SETUP_TR.md](./SUPABASE_SETUP_TR.md).

Kurulum sırası: `schema.sql` → `moderation.sql` → `storage.sql` → `20261219_follow_identity_guard.sql` → `20261219_admin_privacy_controls.sql` → `20261219_server_notifications.sql` → `20261219_stories_24h.sql` → `20261219_group_member_management.sql` → `20261219_business_directory.sql` → `20261219_function_privileges_and_story_block_guard.sql` → `20261219_move_atlas_security_helpers_to_private_schema.sql` → `20261219_authenticated_data_api_grants.sql` → `20261219_revoke_story_update_privilege.sql` → `20261219_rls_performance_policy_cleanup.sql` → `20261219_atlas_invite_links_and_signup_tracking.sql` → `20261219_business_entertainment_category.sql` → `20261219_missing_foreign_key_indexes.sql`. Yönetici rolü SQL Editor'den ayrıca ve açıkça atanır.

**Önemli:** `20261219_support_tables_and_avatars.sql` tekrarlı eski bir taslaktır; çalıştırılmamalıdır.

## Önemli sınırlar
Yerel örnek gönderi ve yorum saklama yalnızca aynı cihaz ve tarayıcıda çalışır; kullanıcılar arasında senkronizasyon sağlamaz. Supabase veritabanı ve güvenlik migration'ları uygulanmıştır. Yönetici rolü henüz bir kullanıcıya atanmadı; ilk hesap oluşturulduktan sonra güvenli şekilde atanmalıdır. Sosyal işlemler, medya ve davet akışları iki ayrı gerçek hesapla uçtan uca test edilmelidir. Grup sohbetinde kurucunun grup adını değiştirmesi, kullanıcı arayıp üye eklemesi/çıkarması ve üyelerin gruptan ayrılması arayüzü eklendi; yeni RLS migration uygulanıp iki hesapla test edilmelidir. Canlı konum özellikleri henüz tamamlanmamıştır. Hikâye özelliği arayüz ve migration olarak eklendi; gerçek hesaplarla medya erişimi/24 saatlik sona erme testleri yapılmalıdır. Service Worker yalnızca uygulama kabuğunu önbelleğe alır; çevrimdışı gönderi senkronizasyonu sağlamaz.

Şema başlangıç altyapısıdır ve genel kullanıma açılmadan önce iki hesapla RLS testleri, medya erişim testleri ve güvenlik incelemesi gerektirir. Tarayıcı koduna asla service_role/secret key eklenmemelidir.
