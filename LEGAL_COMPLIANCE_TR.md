# ATLAS — Hukuk ve gizlilik uyum çalışma dosyası

> **TASLAK / İÇ KULLANIM.** Bu belge yayımlanacak gizlilik politikası veya hukuki görüş değildir. Gerçek veri akışları, veri sorumlusu kimliği, saklama süreleri ve tedarikçi sözleşmeleri doğrulanmadan kullanıcıya sunulamaz. Yayın öncesinde KVKK ve gerekiyorsa GDPR konusunda çalışan hukukçu incelemelidir.

## İşletme / veri sorumlusu bilgisi — kullanıcı beyanı
- Kullanıcının teyit ettiği işletme unvanı: **Ahmet Bora Uncuoğlu (şahıs işletmesi)**.
- ATLAS bu şahıs işletmesi adına yürütülecek.
- “Afina” adı, kullanıcı tarafından son mesajda resmî işletme unvanı olarak teyit edilmediği için yasal metinlerde işletme unvanı olarak kullanılmayacak.
- [ ] Kullanıcı beyanındaki unvanın vergi levhası/ticari kayıttaki yazımıyla birebir aynı olduğu yayın öncesinde güvenli kanaldan doğrulanmalı.
- ATLAS destek ve KVKK başvuru e-postası (kullanıcının verdiği): **borauncuoglu@hotmail.com**.
- İşletme/tebligat adresi (kullanıcının bildirdiği): **Andifli Mah., Beyhan Cenkci Cad., Bilal Akbah Sok., No: 3, A Blok, No: 2, Kaş/Antalya**.
- [ ] Adresin resmî kayıtlardaki yazımı, bağımsız bölüm ve tebligata elverişliliği doğrulanmalı; e-posta adresinin düzenli takip edildiği teyit edilmeli.
- [ ] Vergi kimlik numarası gibi hassas işletme bilgileri sohbet üzerinden paylaşılmamalı; gerekli belgeler güvenli kanaldan muhasebeci/hukukçu ile teyit edilmeli.

## Mevcut teknik gözlemler
- Supabase projesinde 17 public tablo var ve hepsinde RLS etkin.
- avatars ve post-media bucket'ları public; story-media private. Kullanıcıya public medya içeriğinin erişim niteliği açıkça anlatılmalı.
- Supabase projesinin canlı proje bilgisinde bölgesi `eu-west-1` (Europe West / Ireland) olarak görünüyor. Bu konum Türkiye dışındadır. Türkiye'den kişisel verilerin bu altyapıya aktarımı KVKK m.9 kapsamında ayrıca değerlendirilmelidir. AB'de sunucu kullanılması tek başına hukuka uygun aktarım anlamına gelmez.
- Kodda gönderi şikâyeti ve kullanıcı engelleme işlevleri mevcut.
- v55 kodunda parola yeniden doğrulaması ve açık metin onayı isteyen hesap silme arayüzü ile JWT doğrulamalı Edge Function eklendi; profil ilişkili kayıtlar için ON DELETE CASCADE ve kullanıcı klasörlerindeki üç medya bucket'ı temizleniyor. Gerçek hesap üzerinde uçtan uca test edilmediği için işlevin tamamlandığı henüz doğrulanmış değildir.
- Gizlilik/kullanım koşulları bağlantıları henüz uygulamaya yayımlanmadı; hukuk metinleri iç taslak durumunda.
- Veri sorumlusu kimliği kullanıcı beyanına göre Ahmet Bora Uncuoğlu (şahıs işletmesi) olarak güncellendi. Destek/KVKK e-postası borauncuoglu@hotmail.com; tebligat adresi kullanıcı tarafından bildirildi. Resmî kayıt ve operasyonel takip doğrulaması bekleniyor.

## Yayın öncesi uyum işleri

### Veri sorumlusu ve envanter
- [x] İşletme unvanı kullanıcı beyanına göre belirlendi: Ahmet Bora Uncuoğlu (şahıs işletmesi).
- [ ] Unvanın resmî kayıttaki yazımı ve bildirilen tebligat adresinin resmî kayıtlardaki yazımı/tebligata elverişliliği güvenli kanaldan doğrulanmalı.
- [x] Destek/KVKK başvuru e-postası kullanıcı tarafından bildirildi: borauncuoglu@hotmail.com.
- [x] İşletme/tebligat adresi kullanıcı tarafından bildirildi: Andifli Mah., Beyhan Cenkci Cad., Bilal Akbah Sok., No: 3, A Blok, No: 2, Kaş/Antalya.
- [ ] E-posta gelen kutusu düzenli takip edilmeli; başvuruların kaydı, kimlik doğrulaması ve yasal yanıt süreleri için iş akışı kurulmalı.
- [ ] KVKK başvuru kanalı ve başvuruların takibi kurulmalı.
- [ ] VERBİS kayıt yükümlülüğü/istisnası işletmenin gerçek yapısına göre hukukçu tarafından belirlenmeli.
- [ ] E-posta, profil, içerik, mesaj, medya, cihaz/oturum, davet, şikâyet ve konum tercihleri için veri envanteri hazırlanmalı.
- [ ] Her veri işleme amacı için hukuki sebep, alıcı, saklama süresi ve varsa yurt dışı aktarım belirlenmeli.

### Aydınlatma, rıza ve çerezler
- [ ] Üyelik, medya, mesajlaşma, konum/keşif, davet ve pazarlama akışlarına uygun aydınlatma hazırlanmalı.
- [ ] Aydınlatma ile açık rıza ayrı sunulmalı. Aydınlatma için “onay/rıza” alınmamalı.
- [ ] Açık rıza yalnızca gerekli olduğu amaçlar için ayrı, isteğe bağlı ve önceden işaretlenmemiş olmalı.
- [ ] Hizmet e-postaları pazarlama iletilerinden ayrılmalı; ticari ileti/İYS yükümlülükleri incelenmeli.
- [ ] Çerez, SDK ve üçüncü taraf izleyiciler taranmalı; zorunlu olmayan izleyiciler varsa uygun tercih/izin mekanizması kurulmalı.

### Kullanıcı hakları ve hesap silme
- [ ] Uygulamada hesap silme talebi veya kolay erişilebilir bir başvuru yolu sunulmalı.
- [ ] Silme; kimlik doğrulama, oturum kapatma, profil/içerik/medya/mesaj/davet ilişkileri ve yasal saklama istisnalarını kapsamalı.
- [ ] Yedeklerden silme/imha takvimi ve kayıt prosedürü belirlenmeli.
- [ ] Erişim, düzeltme, silme ve diğer ilgili kişi başvuruları için süreç kurulmalı.

### Güvenlik ve moderasyon
- [ ] RLS ve Storage erişimleri iki gerçek hesapla kullanıcılar arası test edilmeli.
- [ ] Yönetici hesaplarında MFA ve asgari yetki uygulanmalı.
- [ ] Şikâyet inceleme, acil bildirim, itiraz ve moderasyon süreci yazılı hâle getirilmeli.
- [ ] Taciz, tehdit, sahte hesap, telif ihlali ve hukuka aykırı içerik bildirim prosedürleri hazırlanmalı.
- [ ] Veri ihlali müdahale, yedekleme ve bildirim sorumluları belirlenmeli.

### Tedarikçiler ve sınır ötesi aktarım
- [ ] Supabase, e-posta, barındırma, analitik ve hata izleme sağlayıcılarının sözleşmeleri/alt işleyenleri incelenmeli.
- [ ] eu-west-1 (Ireland) veri konumu için KVKK m.9 kapsamındaki geçerli aktarım mekanizması hukukçu tarafından belirlenmeli.
- [ ] AB/AEA kullanıcıları hedeflenir veya izlenirse GDPR kapsamı ve ek yükümlülükler incelenmeli.

## Hazırlanacak ayrı belgeler
1. KVKK aydınlatma metni (gerçek veri işleme faaliyetlerine göre).
2. Gizlilik politikası.
3. Kullanım koşulları ve üyelik sözleşmesi.
4. Topluluk kuralları ve şikâyet/moderasyon politikası.
5. Çerez bildirimi ve tercih ekranı (kullanılıyorsa).
6. Saklama-imha prosedürü ve veri ihlali müdahale prosedürü.

Bu belgeler işletmenin kimliği, gerçek veri akışları ve tedarikçi anlaşmaları doğrulanmadan kesin ifadelerle yayımlanmamalıdır.

## Resmî kaynaklar
- 6698 sayılı KVKK: https://www.mevzuat.gov.tr/MevzuatMetin/1.5.6698.htm
- KVKK Aydınlatma yükümlülüğü: https://www.kvkk.gov.tr/Icerik/2033/Aydinlatma-Yukumlulugu-
- KVKK 18.02.2026 tarihli 2026/347 sayılı ilke kararı duyurusu: https://www.kvkk.gov.tr/Icerik/8710/veri-sorumlulari-tarafindan-acik-riza-ve-aydinlatma-metinlerinin-ayri-ayri-duzenlenmesi-gerektigi-hakkinda-kisisel-verileri-koruma-kurulunun-18-02-2026-tarihli-ve-2026-347-sayili-ilke-kararina-iliskin-kamuoyu-duyurusu
- KVKK silme/yok etme/anonimleştirme: https://www.kvkk.gov.tr/Icerik/2038/kisisel-verilerin-silinmesi-yok-edilmesi-veya-anonim-hale-getirilmesi

## Yayın kararı
Bu kritik maddeler, hukukçu incelemesi ve gerçek kullanıcılarla teknik testler bitmeden ATLAS “mevzuata tamamen uygundur” şeklinde tanıtılmamalı ve geniş kitleye açılmamalıdır. Bu dosya hukuki uygunluk garantisi değildir.
