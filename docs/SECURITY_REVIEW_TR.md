# ATLAS — Güvenlik incelemesi (19.12.2026)

Bu not, GitHub deposundaki `supabase/schema.sql` dosyasının statik incelemesine dayanır. Canlı Supabase projesinde uygulanmış veya test edilmiş olduğu anlamına gelmez.

## Bu turda eklenen koruma

- `supabase/migrations/20261219_follow_identity_guard.sql` eklendi.
- Mevcut RLS politikası, takip isteğini alan kullanıcının satırın `status` alanını güncellemesine izin veriyor. Eklenen trigger, aynı UPDATE sırasında `follower_id` veya `following_id` değerlerinin değiştirilmesini engeller.
- Takip isteğini kabul/reddetme için gereken `status` güncellemesi açık kalır.
- Migration tekrar çalıştırılabilir şekilde yazılmıştır.

## Yayın öncesi çözülmesi gerekenler

1. **Gizli profil erişimi:** Şu an profil SELECT politikası tüm profilleri görünür kılıyor; gönderi SELECT politikası da tüm giriş yapmış kullanıcılara açık. `is_private` alanı tek başına içerik gizliliği sağlamaz. Gizli profillerin gönderileri ve medya erişimi için tutarlı bir takipçi/yetki modeli kurulmalı.
2. **Medya depolama:** `post-media` bucket herkese açık. Bu, gönderi medyasının URL'sini bilen herkesin içeriği görüntüleyebilmesi demektir. Gizli hesaplar desteklenecekse özel bucket ve imzalı URL yaklaşımına geçilmeli.
3. **Bildirim güveni:** İstemciden doğrudan bildirim ekleme politikası, kullanıcının kendi actor_id'siyle başka bir recipient için bildirim oluşturmasına izin veriyor. Bildirim üretimi mümkünse doğrulanmış veritabanı fonksiyonlarına taşınmalı; spam/istismar kontrolleri eklenmeli.
4. **RLS senaryoları:** İki ayrı test hesabıyla; takip isteği, kabul, gizli profil gönderisi, mesaj üyeliği, medya yükleme/silme ve bildirim erişimi test edilmeli.
5. **Yedekleme ve geri dönüş:** Migration'lar canlı veritabanına uygulanmadan önce Supabase yedeği alınmalı.

## Uygulama sırası

- Önce mevcut şema ve bu migration, Supabase SQL Editor üzerinden kontrollü biçimde uygulanmalı.
- Ardından yukarıdaki gizlilik ve bildirim maddeleri çözülmeli.
- Son olarak iki hesaplı test ve mobil tarayıcı testi tamamlanmalı.

**Durum:** Migration GitHub'a eklendi; canlı Supabase veritabanında henüz çalıştırıldığı doğrulanmadı.
