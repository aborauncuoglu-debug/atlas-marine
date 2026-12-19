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
`supabase-config.js` dosyasına proje URL'si ve public publishable key eklenmiştir. ATLAS arayüzünde e-posta ile kayıt, giriş, çıkış, parola sıfırlama ve profil düzenleme akışları hazırlanmıştır. Veritabanı şeması SQL Editor'de başarıyla çalıştırılmadan bu özellikler canlı olarak doğrulanamaz.


## 5. Engelleme ve şikâyet altyapısı
1. `supabase/schema.sql` çalıştıktan sonra `supabase/moderation.sql` dosyasının tamamını SQL Editor'de çalıştır.
2. Table Editor'de `user_blocks` ve `reports` tablolarının oluştuğunu doğrula.
3. Bu aşamada ATLAS akışında sunucuya kaydedilmiş gönderiler için **Bildir** ve **Engelle** kontrolleri bulunur. Bildirimler `reports` tablosuna kaydedilir; engellenen kullanıcıların gönderileri oturum açmış kullanıcının akışından filtrelenir. Yönetici inceleme paneli ve gelişmiş moderasyon araçları henüz tamamlanmamıştır. Engelleme, akış ve mesaj erişiminde veritabanı RLS politikalarıyla da uygulanır.

## 6. Fotoğraf/video ve profil fotoğrafı depolamayı etkinleştir
1. `supabase/storage.sql` dosyasının tamamını SQL Editor'e yapıştırıp Run ile çalıştır.
2. Storage bölümünde `post-media` adlı bucket'ın oluştuğunu doğrula. Bucket medya görüntüleme için herkese açıktır; yükleme, güncelleme ve silme yalnızca oturum açmış kullanıcının kendi kullanıcı klasörüyle sınırlandırılır.
3. Gönderi oluştururken JPEG, PNG, WebP, GIF, MP4, WebM veya MOV dosyası seçilebilir. Dosya sınırı 20 MB'dır.
4. Aynı SQL dosyası `avatars` bucket'ını da kurar. Profil düzenleme ekranından JPG, PNG veya WebP formatında, en fazla 5 MB profil fotoğrafı yüklenebilir.

## 7. ATLAS uygulamasını aç ve test et
1. GitHub Pages üzerinden yayınlanan ATLAS adresini aç.
2. Sağ üstteki **Giriş yap** düğmesinden kayıt ve giriş ekranını aç.
3. E-posta doğrulaması kullanacaksan Supabase Authentication → URL Configuration bölümünde yayın adresini Site URL / Redirect URLs listesine ekle.
4. SQL şeması ve moderasyon migration'ı kurulup test edilene kadar kayıt, mesajlaşma ve sosyal işlemleri canlı kullanım için değerlendirme.

## Güvenlik notu
Şema başlangıç altyapısıdır. Yayın öncesi özel profil görünürlüğü, takip istekleri, engelleme/şikâyet, medya bucket politikaları, grup üyeliği ve bildirim üretimi için ek güvenlik incelemesi ve test gerekir.


## Mobil tarayıcı notu
SQL dosyasını GitHub'dan açarken tarayıcının sayfa çevirisini kapat. SQL kodu çevrilirse `CREATE`, `TABLE`, `IF NOT EXISTS` gibi anahtar kelimeler bozulur ve PostgreSQL sözdizimi hatası verir. Supabase SQL Editor'de kodun İngilizce/orijinal hali görünmelidir. SQL'i çalıştırmadan önce editörde tam dosyanın bulunduğunu kontrol et.
