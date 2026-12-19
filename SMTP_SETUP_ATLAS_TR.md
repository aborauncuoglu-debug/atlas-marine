# ATLAS — E-posta doğrulama / özel SMTP kurulum planı

> **İç operasyon belgesi.** SMTP parolası, API anahtarı veya Supabase erişim token'ı bu dosyaya ya da sohbet mesajlarına yazılmamalıdır. Kimlik bilgileri yalnızca sağlayıcının güvenli panelinde ve Supabase Dashboard'da girilmelidir.

## Teşhis (19 Aralık 2026)
- Supabase Auth günlüklerinde `/signup` istekleri için `429` ve `over_email_send_rate_limit` hataları görüldü.
- Aynı saat içinde çok sayıda doğrulama isteği sınırlandırılmış.
- Supabase'in varsayılan e-posta göndericisi üretim için uygun değildir: yalnızca proje ekibindeki yetkili adreslere gönderim yapar ve düşük saatlik kota uygular.
- Veritabanında 3 Auth kullanıcısı ve 3 profil kaydı bulunuyor; iki hesap e-posta doğrulaması bekliyor. Bu, profil oluşturma tetikleyicisinin bu kayıtlar için çalıştığını gösterir. Gerçek e-posta teslimatı ayrı konudur.
- E-posta doğrulamasını kapatmak çözüm olarak kullanılmayacak.

## Önerilen kurulum
1. ATLAS için kontrol edilen bir gönderim alan adı belirle (ör. `auth.senin-alan-adin`). Henüz alan adı yoksa satın alma yapılmadan önce işletme sahibinin onayı alınmalı.
2. SMTP destekleyen bir işlem e-postası sağlayıcısında hesap aç. Örnek: Resend, Brevo, Postmark, Amazon SES veya SendGrid.
3. Sağlayıcı panelinde alan adını doğrula; sağlayıcının verdiği SPF ve DKIM DNS kayıtlarını ekle. DMARC politikası da yapılandırılsın.
4. Sağlayıcının SMTP host, port, kullanıcı adı ve SMTP parolasını güvenli şekilde al.
5. Supabase Dashboard > Authentication > SMTP Settings bölümünde Custom SMTP'yi etkinleştir. From name: `ATLAS`; From address: doğrulanmış gönderim alan adındaki bir adres (ör. `no-reply@auth.senin-alan-adin`). Host, port, user ve password alanlarını Dashboard'a gir.
6. Authentication > URL Configuration içinde Site URL'yi `https://aborauncuoglu-debug.github.io/atlas-marine/` olarak ayarla ve aynı adresi Redirect URLs allowlist'ine ekle. Kullanılan diğer gerçek yönlendirme adresleri de açıkça eklenmeli; joker/geniş izinlerden kaçınılmalı.
7. Authentication > Email Templates > Confirm signup şablonunda `{{ .ConfirmationURL }}` bağlantısı bulunmalı. Gönderen adı ATLAS olmalı; e-posta yalnızca hesap doğrulaması içermeli, pazarlama içermemeli.
8. Önce işletme sahibinin kontrolündeki test adresine bir kayıt e-postası gönder. Gelen kutusu, Spam, bağlantı, doğru siteye dönüş, doğrulama sonrası giriş ve profil oluşturma adımlarını uçtan uca test et.
9. Ardından farklı sağlayıcılarda (Gmail, Outlook/Hotmail) en az iki test adresiyle doğrula. Başarılı testten sonra e-posta limitlerini beklenen hacme göre artır; CAPTCHA ve kötüye kullanım korumasını açık tut.

## Güvenlik kuralları
- E-posta doğrulamasını devre dışı bırakma.
- SMTP parolasını, API anahtarını, Supabase service-role anahtarını veya erişim token'ını sohbetten paylaşma.
- Ücretli alan adı veya sağlayıcı aboneliği işletme sahibinin açık onayı olmadan satın alınmamalı.
- Pazarlama e-postaları ile hesap doğrulama / şifre sıfırlama e-postaları ayrı sistemlerde tutulmalı.
- E-posta teslimat logları ve başarısızlıklar takip edilmeli; kullanıcıya “e-posta gönderildi” yalnızca sağlayıcı isteği kabul ettiyse söylenmeli, teslim edildiği iddia edilmemeli.

## Kurulum için işletme sahibinden gereken tek bilgi
ATLAS için kullanılacak ve DNS yönetimine erişimi bulunan bir alan adı var mı? Varsa alan adını bildir; yoksa alan adı satın alma ve sağlayıcı maliyetini ayrıca onaya sun.