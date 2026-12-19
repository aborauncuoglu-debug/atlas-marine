# ATLAS yayın öncesi kontrol listesi

## Tamamlanan altyapı
- [x] Mobil uyumlu sosyal ağ arayüzü ve ana gezinme
- [x] PWA manifesti, ATLAS çapa ikonu ve uygulama kabuğu önbelleği
- [x] GitHub Actions dağıtım doğrulaması (v41 başarılı)
- [x] Supabase projesi ve 17 temel tablo
- [x] 17 tabloda Row Level Security (RLS) etkin
- [x] Yabancı anahtar indeksleri eklendi; performans danışmanında bu başlık temiz
- [x] Kayıt/giriş/çıkış ve parola sıfırlama arayüzleri
- [x] Profil, sosyal akış, hikâyeler, mesajlaşma, davet ve işletme rehberi için temel arayüz/veritabanı altyapısı

## Genel kullanıma açılmadan önce
- [x] Kayıt ekranına doğrulama e-postası yeniden gönderme ve doğrulanmamış e-posta için açıklayıcı hata akışı eklendi (v54 kod değişikliği; SMTP olmadan teslimat doğrulanamaz)
- [ ] Supabase Auth için özel SMTP yapılandır; varsayılan gönderici 2 e-posta/saat sınırına sahip ve yalnızca ekip adreslerine gönderim yapıyor
- [ ] Gerçek e-posta adresine doğrulama teslimatı, bağlantı dönüşü ve ilk giriş uçtan uca test edilsin
- [ ] Supabase Auth içinde sızdırılmış parola korumasını etkinleştir
- [ ] İki ayrı gerçek hesapla kayıt, e-posta doğrulama, giriş ve parola sıfırlamayı uçtan uca test et
- [ ] İki hesapla takip, gönderi, yorum, beğeni, engelleme, şikâyet ve gizli profil RLS testlerini tamamla
- [ ] Fotoğraf/video yükleme, imzalı medya erişimi ve hikâyelerin 24 saat sonra sona ermesini test et
- [ ] Birebir/grup mesajları ve bildirimleri gerçek hesaplarla test et
- [ ] Türkiye ve Avrupa için kapsamlı, aranabilir marina/liman rehberini tamamla; kayıtları doğrula
- [ ] Gizlilik politikası, kullanım koşulları, topluluk kuralları ve destek iletişim kanalını yayımla
- [ ] Android/iOS cihazlarında kayıt ekranı, klavye, alt butonlar ve erişilebilirlik testlerini tamamla
- [ ] Yedekleme, hata izleme ve kötüye kullanım/rate-limit kontrollerini doğrula

## Hukuk ve KVKK uyum kapısı
- [x] İşletme iletişim bilgileri kullanıcı beyanıyla hukuk çalışma dosyasına işlendi (resmî kayıt doğrulaması bekliyor)
- [x] KVKK, gizlilik, kullanım koşulları ve topluluk kuralları için iç taslak oluşturuldu (`LEGAL_TEXTS_DRAFT_TR.md`); yayıma hazır değil
- [ ] LEGAL_COMPLIANCE_TR.md içindeki veri envanteri, veri sorumlusu kimliği ve hukuki inceleme tamamlanmalı
- [ ] Hesap silme ve ilgili kişi başvuru akışı gerçek veriler üzerinde test edilmeli
- [ ] Supabase eu-west-1 (Ireland) konumu için yurt dışına veri aktarım mekanizması hukukçu tarafından doğrulanmalı
- [ ] Aydınlatma metni ve açık rıza ayrı tasarlanmalı; pazarlama izinleri ve çerez tercihleri ayrıca ele alınmalı
- [ ] Gizlilik, kullanım koşulları, topluluk kuralları ve destek iletişim bilgileri doğrulanıp yayımlanmalı
- [ ] KVKK/GDPR kapsamı ve VERBİS yükümlülüğü hukukçu tarafından değerlendirilmelidir

## Sürüm notları
- v55: kayıt doğrulama e-postasını yeniden gönderme akışı, doğrulanmamış e-posta giriş mesajı ve güvenli hesap silme Edge Function'ı eklendi; gerçek cihaz/e-posta ve hesap silme testi bekliyor.
- v41 dağıtım doğrulaması başarılı.
- v42 için PWA önbellek anahtarı güncellendi.
- Supabase performans danışmanında eksik yabancı anahtar indeksleri giderildi.
- Sızdırılmış parola koruması, Supabase Dashboard Auth ayarından etkinleştirilmelidir; canlı ayar henüz doğrulanmadı.

## Yayın durumu
ATLAS henüz herkese açık üretim ürünü olarak değerlendirilmemelidir. Arayüz ve önemli backend parçaları hazır olsa da gerçek kullanıcılarla uçtan uca güvenlik/işlev testleri ve marina verisinin kapsam kontrolü tamamlanmadan genel davet yapılmamalıdır.
