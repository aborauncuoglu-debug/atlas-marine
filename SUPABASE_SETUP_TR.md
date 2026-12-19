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
3. Sunucuya kaydedilmiş gönderiler için Bildir ve Engelle kontrolleri bulunur. Bildirimler `reports` tablosuna kaydedilir; engellenen kullanıcıların gönderileri ve engellenen kişilerle mesaj erişimi RLS politikalarıyla sınırlandırılır. Yönetici inceleme paneli ve gelişmiş moderasyon araçları henüz tamamlanmamıştır.

## 6. Fotoğraf/video ve profil fotoğrafı depolamayı etkinleştir
1. `supabase/storage.sql` dosyasının tamamını SQL Editor'e yapıştırıp Run ile çalıştır.
2. Storage bölümünde `post-media` ve `avatars` bucket'larının oluştuğunu doğrula. Bucket'lar medya görüntüleme için herkese açıktır; yükleme, güncelleme ve silme yalnızca oturum açmış kullanıcının kendi kullanıcı klasörüyle sınırlandırılır.
3. Gönderi oluştururken JPEG, PNG, WebP, GIF, MP4, WebM veya MOV dosyası seçilebilir. Dosya sınırı 20 MB'dır.
4. Profil düzenleme ekranından JPG, PNG veya WebP formatında, en fazla 5 MB profil fotoğrafı yüklenebilir.

## 7. Takip kimliği güvenliği
`supabase/migrations/20261219_follow_identity_guard.sql` dosyası, takip kaydında takip eden ve takip edilen kullanıcı kimliklerinin sonradan değiştirilmesini engelleyen ek bir koruma sağlar. Bunu `schema.sql`, `moderation.sql` ve `storage.sql` kurulumlarından sonra çalıştır.

> Önemli: `20261219_support_tables_and_avatars.sql` eski/tekrarlı bir taslak migration'dır. `moderation.sql` ve `storage.sql` ile aynı tabloları, bucket'ları ve politikaları yeniden tanımlayabildiği için çalıştırmayın.

## 8. ATLAS uygulamasını aç ve test et
1. GitHub Pages üzerinden yayınlanan ATLAS adresini aç.
2. Sağ üstteki Giriş yap düğmesinden kayıt ve giriş ekranını aç.
3. E-posta doğrulaması kullanacaksan Supabase Authentication → URL Configuration bölümünde yayın adresini Site URL / Redirect URLs listesine ekle.
4. SQL dosyaları uygulanıp iki ayrı kullanıcı hesabıyla test edilene kadar kayıt, mesajlaşma ve sosyal işlemleri canlı kullanım için değerlendirme.

## Güvenlik notu
Şema başlangıç altyapısıdır. Yayın öncesi özel profil görünürlüğü, takip istekleri, engelleme/şikâyet, medya bucket politikaları, grup üyeliği ve bildirim üretimi için ek güvenlik incelemesi ve test gerekir.

## Mobil tarayıcı notu
SQL dosyasını GitHub'dan açarken tarayıcının sayfa çevirisini kapat. SQL kodu çevrilirse PostgreSQL anahtar kelimeleri bozulabilir. SQL'i çalıştırmadan önce editörde tam dosyanın orijinal İngilizce kodunun bulunduğunu kontrol et.
