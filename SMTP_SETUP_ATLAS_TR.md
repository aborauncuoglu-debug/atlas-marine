# ATLAS — E-posta doğrulama / özel SMTP kurulum planı

> **İç operasyon belgesi.** SMTP parolası, API anahtarı, Supabase erişim token'ı veya service-role anahtarı bu dosyaya ya da sohbet mesajlarına yazılmamalıdır. Kimlik bilgileri yalnızca sağlayıcının ve Supabase Dashboard'un güvenli panellerine girilmelidir.

## Güncel teşhis (19 Aralık 2026)
- ATLAS'ın özel alan adı: `https://atlasmarine.com.co` (kullanıcı cihazında ana adresin açıldığı doğrulandı).
- Supabase Auth günlüklerinde kayıt/doğrulama istekleri için `429 over_email_send_rate_limit` hataları görüldü. Varsayılan gönderici üretim kayıtları için uygun değil.
- Supabase projesi aktif. Veritabanında daha önce kayıtlı kullanıcı/profil kayıtları var; ancak bu, e-postaların teslim edildiğini kanıtlamaz.
- E-posta doğrulaması kapatılmayacak.

## Önerilen kurulum
1. İşlemsel e-posta için **Resend** kullanılabilir. Gönderim alan adı olarak ana web sitesinden ayrı `mail.atlasmarine.com.co` alt alan adını kullan. (Resend hesabı ve DNS doğrulaması henüz yapılmış değildir.)
2. Resend hesabında `mail.atlasmarine.com.co` alan adını ekle. Sağlayıcının o hesap için verdiği SPF ve DKIM DNS kayıtlarını Cloudflare DNS'e aynen ekle. Kayıt isim/değerlerini tahmin etme. Sağlayıcının istediği DMARC kaydını da ekle.
3. Sağlayıcı panelinde alan adı doğrulanınca SMTP host, port, kullanıcı adı ve SMTP parolasını al. Bu sırları sohbete veya GitHub'a koyma.
4. Supabase Dashboard > Authentication > SMTP Settings bölümünde Custom SMTP'yi etkinleştir. From name: `ATLAS`; From address: `no-reply@mail.atlasmarine.com.co` (yalnızca sağlayıcı doğrulamasından sonra). Host, port, user ve password alanlarını Dashboard'a gir.
5. Supabase Dashboard > Authentication > URL Configuration:
   - Site URL: `https://atlasmarine.com.co/`
   - Redirect URLs listesine `https://atlasmarine.com.co/**` ekle.
   - Geliştirme gerekiyorsa `http://localhost:3000/**` ayrı kayıt olarak tut.
   - Eski GitHub Pages adresini yalnızca hâlâ kullanılacaksa allowlist'te bırak; gerekmiyorsa kaldır.
6. Authentication > Email Templates > Confirm signup şablonunda `{{ .ConfirmationURL }}` bağlantısının bulunduğunu doğrula. Gönderen adı ATLAS olmalı.
7. Önce işletme sahibinin kontrolündeki test adresiyle kayıt ol. Gelen kutusu/Spam, bağlantının `https://atlasmarine.com.co` adresine dönüşü, doğrulama sonrası giriş ve profil oluşturmayı uçtan uca test et.
8. Sonra Gmail ve Outlook/Hotmail adresleriyle ikinci tur test yap. Başarılı testten sonra gönderim limitlerini beklenen hacme göre ayarla; CAPTCHA ve kötüye kullanım korumasını açık tut.

## Güvenlik kuralları
- E-posta doğrulamasını devre dışı bırakma.
- SMTP parolasını, API anahtarını, Supabase service-role anahtarını veya erişim token'ını sohbetten paylaşma.
- Ücretli abonelik veya satın alma, açık maliyet onayı olmadan yapılmamalı.
- Pazarlama e-postaları ile hesap doğrulama/şifre sıfırlama e-postalarını ayrı tut.
- İstek kabul edildi mesajını teslimat garantisi gibi gösterme; gerçek teslimatı gelen kutusu ve sağlayıcı loglarıyla doğrula.

## Henüz tamamlanmamış işler
- Resend hesabı açılması ve `mail.atlasmarine.com.co` alan adının doğrulanması.
- Cloudflare'e sağlayıcının verdiği SPF/DKIM/DMARC kayıtlarının eklenmesi.
- Supabase Custom SMTP ve URL Configuration ayarlarının yapılması.
- Gerçek e-posta teslimatı ve doğrulama bağlantısının uçtan uca testi.
