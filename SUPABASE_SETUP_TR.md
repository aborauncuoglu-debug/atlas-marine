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
4. Table Editor bölümünde profiles, posts, follows, post_likes, comments, conversations, conversation_members, messages ve notifications tablolarının oluştuğunu doğrula.

## 3. Uygulama anahtarlarını al
Supabase Project Settings → API bölümünden Project URL ve anon/publishable key değerlerini al.
Bu iki değeri yalnızca istemci tarafında kullan. service_role/secret key'i asla tarayıcıya, mobil uygulamaya veya GitHub'a koyma.

## 4. Sonraki bağlantı adımı
Frontend'e Supabase istemcisi eklenecek; kayıt/giriş, profil, gönderi akışı ve medya depolama sırayla bağlanacak. Gerçek hesap ve veri akışı test edilmeden uygulamayı halka açık sosyal ağ olarak duyurma.


## 5. Engelleme ve şikâyet altyapısı
1. `supabase/schema.sql` çalıştıktan sonra `supabase/moderation.sql` dosyasının tamamını SQL Editor'de çalıştır.
2. Table Editor'de `user_blocks` ve `reports` tablolarının oluştuğunu doğrula.
3. Bu aşama veritabanı tablolarını ve temel RLS kurallarını hazırlar; uygulama içi şikâyet ekranı, yönetici inceleme paneli ve engellenen kullanıcıların akış/mesaj görünürlüğünden filtrelenmesi ayrıca geliştirilmelidir.

## 5. ATLAS uygulamasına bağlantı bilgilerini gir
1. GitHub deposunda kökteki `supabase-config.js` dosyasını aç.
2. Edit (kalem) ile `url` alanına Project URL, `anonKey` alanına anon/publishable key değerini yaz.
3. Commit changes ile kaydet. Bu dosya yalnızca tarayıcıda kullanılabilen public anahtarı içindir; service_role/secret key kesinlikle girilmemelidir.
4. ATLAS sayfasını yenile. Sağ üstteki **Giriş yap** düğmesinden kayıt ve giriş ekranını aç.
5. E-posta doğrulaması kullanacaksan Supabase Authentication → URL Configuration bölümünde yayın adresini Site URL / Redirect URLs listesine ekle.

## Güvenlik notu
Şema başlangıç altyapısıdır. Yayın öncesi özel profil görünürlüğü, takip istekleri, engelleme/şikâyet, medya bucket politikaları, grup üyeliği ve bildirim üretimi için ek güvenlik incelemesi ve test gerekir.
