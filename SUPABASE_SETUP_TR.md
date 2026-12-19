# ATLAS — Supabase bağlantı rehberi

Bu rehber, ATLAS prototipini gerçek kullanıcı hesapları ve sunucu verisiyle bağlamak için hazırlanmıştır.

## 1. Supabase projesi oluştur
1. https://supabase.com/dashboard adresini aç ve giriş yap.
2. New project seçeneğiyle ATLAS adında bir proje oluştur.
3. Veritabanı parolasını güvenli bir yerde sakla; GitHub'a veya uygulama koduna koyma.

## 2. Veritabanını kur
1. Supabase projesinde SQL Editor bölümünü aç.
2. GitHub deposundaki `supabase/schema.sql` dosyasının tamamını kopyala.
3. SQL Editor'e yapıştırıp Run ile çalıştır.
4. Table Editor bölümünde profiles, posts, follows, post_likes, comments, conversations, conversation_members, messages ve notifications tablolarının oluştuğunu doğrula. `messages` tablosunun `supabase_realtime` yayınına eklendiğini de kontrol et.

## 3. Uygulama anahtarlarını al
Supabase Project Settings → API bölümünden Project URL ve anon/publishable key değerlerini al.
Bu iki değeri yalnızca istemci tarafında kullan. service_role/secret key'i asla tarayıcıya, mobil uygulamaya veya GitHub'a koyma.

## 4. ATLAS istemci bağlantısı
`supabase-config.js` dosyasına proje URL'si ve public publishable key değerleri eklenmiştir. ATLAS arayüzünde e-posta ile kayıt, giriş, çıkış, parola sıfırlama ve profil düzenleme akışları hazırlanmıştır. Veritabanı şeması SQL Editor'de başarıyla çalıştırılmadan bu özellikler canlı olarak doğrulanamaz.

## 5. Engelleme ve şikâyet altyapısı
1. `supabase/schema.sql` çalıştıktan sonra `supabase/moderation.sql` dosyasının tamamını SQL Editor'de çalıştır.
2. Table Editor'de `user_blocks` ve `reports` tablolarının oluştuğunu doğrula.
3. Sunucuya kaydedilmiş gönderiler için Bildir ve Engelle kontrolleri bulunur. Bildirimler `reports` tablosuna kaydedilir; engelleme kuralları veritabanı RLS politikalarıyla uygulanır.

## 6. Fotoğraf/video ve profil fotoğrafı depolamayı etkinleştir
1. `supabase/storage.sql` dosyasının tamamını SQL Editor'e yapıştırıp Run ile çalıştır.
2. Storage bölümünde `post-media` ve `avatars` bucket'larının oluştuğunu doğrula. Bucket'lar medya görüntüleme için herkese açıktır; yükleme, güncelleme ve silme yalnızca oturum açmış kullanıcının kendi kullanıcı klasörüyle sınırlandırılır.
3. Gönderi oluştururken JPEG, PNG, WebP, GIF, MP4, WebM veya MOV dosyası seçilebilir. Dosya sınırı 20 MB'dır.
4. Profil düzenleme ekranından JPG, PNG veya WebP formatında, en fazla 5 MB profil fotoğrafı yüklenebilir.

## 7. Takip kimliği güvenliği
`supabase/migrations/20261219_follow_identity_guard.sql` dosyası, takip kaydında takip eden ve takip edilen kullanıcı kimliklerinin sonradan değiştirilmesini engelleyen ek bir koruma sağlar. Bunu `schema.sql`, `moderation.sql` ve `storage.sql` kurulumlarından sonra çalıştır.

> Önemli: `20261219_support_tables_and_avatars.sql` eski/tekrarlı bir taslak migration'dır. `moderation.sql` ve `storage.sql` ile aynı tabloları, bucket'ları ve politikaları yeniden tanımlayabildiği için çalıştırmayın.

## 8. Özel profiller ve yönetici moderasyon paneli
1. `supabase/migrations/20261219_admin_privacy_controls.sql` dosyasını SQL Editor'de çalıştır. Bu migration özel profillerin ve gönderilerinin yalnızca profil sahibine ve kabul edilmiş takipçilere görünmesini sağlar; şikâyet yönetimini de yönetici rolüyle sınırlar.
2. Yönetici yetkisi otomatik verilmez. Önce ATLAS'ta yönetici olacak kullanıcı hesabını normal kayıt akışıyla oluştur.
3. SQL Editor'de aşağıdaki komutu çalıştırarak yalnızca kendi yönetici e-posta adresin için rol tanımla (e-posta adresini kendin değiştir):

   ```sql
   insert into public.atlas_admins(user_id)
   select id from auth.users where email = 'ADMIN_EMAIL_HERE'
   on conflict (user_id) do nothing;
   ```
4. Yönetici hesabıyla çıkış yapıp yeniden giriş yap. Profil ekranında Yönetim paneli düğmesi görünür; burada şikâyetleri listeleyebilir ve durumlarını değiştirebilirsin.
5. Bu rolü yalnızca güvenilir yönetici hesaplarına ver. Yönetici tablosuna kullanıcı uygulamasından kayıt eklenemez.

## 9. Güvenilir bildirim üretimi
`supabase/migrations/20261219_server_notifications.sql` dosyasını çalıştır. Takip, beğeni, yorum ve mesaj bildirimleri artık veritabanı tetikleyicileriyle üretilir; istemci uygulaması başka kullanıcılara sahte bildirim ekleyemez.

## 10. 24 saatlik hikâyeleri etkinleştir
1. `supabase/migrations/20261219_stories_24h.sql` dosyasının tamamını SQL Editor'de çalıştır.
2. `supabase/migrations/20261219_group_member_management.sql` dosyasının tamamını çalıştır. Grup kurucusu grup üyelerini çıkarabilir; diğer üyeler gruptan ayrılabilir.
2. Storage bölümünde `story-media` bucket'ının **private** olduğunu doğrula. Bu bucket hikâye medyalarını herkese açık URL ile sunmaz; ATLAS yalnızca hikâyeyi görmeye yetkili oturumlara imzalı bağlantı üretir.
3. Hikâyeler en fazla 20 MB JPEG, PNG, WebP, GIF, MP4, WebM veya MOV kabul eder. Hikâyeler veritabanında 24 saat sonra erişim dışı kalır.
4. Gizli profildeki hikâyeleri yalnızca profil sahibi ve kabul edilmiş takipçiler görebilir. Engelleme ilişkisi olan hesaplar birbirlerinin hikâyelerini göremez.
5. İki hesapla test et: herkese açık profil, gizli profil/takip isteği, engelleme, video oynatma ve 24 saatlik süre.

## 11. ATLAS uygulamasını aç ve test et
1. GitHub Pages üzerinden yayınlanan ATLAS adresini aç.
2. Sağ üstteki Giriş yap düğmesinden kayıt ve giriş ekranını aç.
3. E-posta doğrulaması kullanacaksan Supabase Authentication → URL Configuration bölümünde yayın adresini Site URL / Redirect URLs listesine ekle.
4. SQL dosyaları uygulanıp iki ayrı kullanıcı hesabıyla test edilene kadar kayıt, mesajlaşma ve sosyal işlemleri canlı kullanım için değerlendirme.

## Güvenlik notu
Şema başlangıç altyapısıdır. Özel profil ve gönderi görünürlüğü migration ile sınırlandırılır; yine de iki ayrı hesapla RLS testleri yapılmalıdır. Gönderi ve profil medyası bucket'ları herkese açık URL ile okunur. Hikâye medyası ayrı private bucket'ta tutulur ve imzalı URL ile sunulur. Grup üyeliği yönetimi migration ile açılır; kurucu/üye yetkileri iki ayrı hesapla test edilmelidir.

## Mobil tarayıcı notu
SQL dosyasını GitHub'dan açarken tarayıcının sayfa çevirisini kapat. SQL kodu çevrilirse PostgreSQL anahtar kelimeleri bozulabilir. SQL'i çalıştırmadan önce editörde tam dosyanın orijinal İngilizce kodunun bulunduğunu kontrol et.


## 12. Denizcilik rehberi ve davet sistemi
- Denizcilik rehberi; marina, tekne servisi/bakım, yakıt, tekne ekipmanı, restoran/kafe, deniz turizmi ve eğlence/etkinlik kategorilerini içerir. Üye önerileri önce incelemeye alınır; yalnızca onaylanan kayıtlar listelenir.
- Profil ekranındaki “Arkadaşlarını ATLAS'a davet et” alanı kişisel davet bağlantısı oluşturur. Bağlantı WhatsApp veya cihazın paylaşım menüsüyle gönderilebilir.
- Davet bağlantısıyla kayıt olan kullanıcılar davet geçmişine kaydedilir. Her davet bağlantısı varsayılan olarak 20 kayıtla ve 90 gün süreyle sınırlandırılır.

## 13. Canlı projeye uygulanan migration sırası
ATLAS projesinde aşağıdaki dosyalar doğrudan uygulanmıştır. Başka bir Supabase projesi kurarken sıralamayı koru:
1. supabase/schema.sql
2. supabase/moderation.sql
3. supabase/storage.sql
4. 20261219_follow_identity_guard.sql
5. 20261219_admin_privacy_controls.sql
6. 20261219_server_notifications.sql
7. 20261219_stories_24h.sql
8. 20261219_group_member_management.sql
9. 20261219_business_directory.sql
10. 20261219_function_privileges_and_story_block_guard.sql
11. 20261219_move_atlas_security_helpers_to_private_schema.sql
12. 20261219_authenticated_data_api_grants.sql
13. 20261219_revoke_story_update_privilege.sql
14. 20261219_rls_performance_policy_cleanup.sql
15. 20261219_atlas_invite_links_and_signup_tracking.sql

20261219_support_tables_and_avatars.sql eski/tekrarlı taslaktır; çalıştırma.
## 13. Güncel ATLAS Supabase kurulum durumu
ATLAS Supabase projesine temel şema ve tüm mevcut migration'lar bağlanıp uygulanmıştır. Oturum açmış istemcinin Data API üzerinden tabloları kullanabilmesi için gerekli en düşük tablo izinleri de tanımlanmıştır. Projede 17 adet public tablo bulunur ve 17'sinde de RLS aktiftir. Davet bağlantısı ve davet üzerinden kayıt takibi tabloları da eklendi. `post-media`, `avatars` ve `story-media` bucket'ları oluşturulmuştur; mesajlar Realtime yayınına eklenmiştir. Güvenlik yardımcı fonksiyonları API'ye açık olmayan `private` şemasına taşınmış, anonim erişimleri kapatılmıştır.

Canlı kullanıcı akışları henüz iki ayrı gerçek hesapla uçtan uca test edilmemiştir. İlk kontrol anında Auth kullanıcı sayısı sıfırdı; yönetici hesabı henüz atanmadı. Yayına almadan önce kayıt/e-posta doğrulama, profil gizliliği, takip isteği, engelleme, mesajlaşma, hikâye imzalı URL'leri ve işletme önerisi/onay ve davet bağlantısı akışları test edilmelidir.
