# ATLAS — Yayın öncesi kalite kontrol listesi

Bu liste, prototipin gerçek kullanıcılarla sınırlı beta testine alınmadan önce uygulanacak kontrolleri tanımlar. Bir özellik yalnızca ilgili test gerçek Supabase projesinde ve en az iki ayrı kullanıcı hesabıyla başarıyla tamamlandığında "geçti" sayılır.

## 1. Backend kurulumu
- [ ] `supabase/schema.sql` Supabase SQL Editor'de hatasız çalıştırıldı.
- [ ] `supabase/moderation.sql` şemadan sonra hatasız çalıştırıldı.
- [ ] `supabase/storage.sql` hatasız çalıştırıldı (dosya depoları için mevcut kurulum adımı).
- [ ] `supabase/migrations/20261219_follow_identity_guard.sql` uygulandı.
- [ ] `supabase/migrations/20261219_support_tables_and_avatars.sql` uygulandı (user_blocks, reports ve avatars bucket).
- [ ] Auth redirect URL'leri yayın adresiyle eşleşiyor.
- [ ] Tarayıcı yapılandırmasında yalnızca public/publishable anahtar var; service-role/secret anahtar yok.
- [ ] RLS etkinliği ve politikalar iki farklı kullanıcıyla doğrulandı.

## 2. Hesap ve profil
- [ ] Yeni e-posta ile kayıt ve e-posta doğrulaması.
- [ ] Giriş, çıkış ve parola sıfırlama.
- [ ] Profil adı, kullanıcı adı, biyografi ve marina/bölge kaydı.
- [ ] Profil fotoğrafı yükleme, yenileme ve başka hesapta görüntüleme.
- [ ] Hatalı/çok büyük dosya ve geçersiz kullanıcı adı kontrolleri.

## 3. Sosyal ağ
- [ ] Gönderi oluşturma ve akışta diğer hesapta görünme.
- [ ] Fotoğraf/video yükleme; izin verilmeyen dosya ve 20 MB sınırı kontrolü.
- [ ] Beğeni, beğeniyi geri alma ve sayaçların iki hesapta tutarlılığı.
- [ ] Yorum ekleme ve yorumların diğer hesapta görünmesi.
- [ ] Gönderi kaydetme ve kaydı kaldırma.
- [ ] Takip, özel hesap takip isteği, kabul ve reddetme.
- [ ] Engelleme ve şikâyet akışları; engellenen hesapların içerik/mesaj erişiminin kesilmesi.

## 4. Mesajlaşma ve bildirimler
- [ ] Birebir sohbet oluşturma ve mesaj gönderme.
- [ ] Grup sohbeti oluşturma, üye ekleme ve üye olmayan hesabın erişememesi.
- [ ] Realtime mesaj güncellemeleri ve bağlantı kesilip geldiğinde geçmişin yüklenmesi.
- [ ] Bildirimlerin doğru alıcıya gitmesi ve okundu durumunun kaydedilmesi.

## 5. Mobil ve yayın
- [ ] Android Chrome ve iOS Safari'de temel ekranlar test edildi.
- [ ] Alt menü, klavye açılması, modal ve ekran kaydırma davranışı kontrol edildi.
- [ ] PWA ana ekrana ekleme, ikon ve açılış testi.
- [ ] Çevrimdışı durum ve bağlantı geri geldiğinde kullanıcıya anlaşılır hata/yeniden deneme sunulması.
- [ ] GitHub Actions kontrolleri başarılı.
- [ ] Yedekleme, hata izleme, gizlilik metni ve kullanım koşulları hazır.

## Yayın kararı
Tüm kritik hesap, RLS, medya, takip ve mesajlaşma kontrolleri geçmeden uygulama herkese açık üretim ürünü olarak duyurulmamalıdır. İlk aşamada davetli, sınırlı beta tercih edilmelidir.
