# ATLAS — Kullanıcıya Sunulacak Hukuk Metinleri (ÖN TASLAK)

> **YAYINLANAMAZ — hukukçu ve teknik doğrulama bekliyor.** Bu metin, mevcut kod ve kullanıcı beyanları temel alınarak hazırlanmış çalışma taslağıdır; hukuki görüş veya mevzuata tam uyum beyanı değildir. Veri envanteri, sağlayıcı sözleşmeleri, saklama süreleri, yurt dışı aktarım mekanizması ve işletme kayıtları doğrulanmadan uygulamaya bağlanmamalı ve kullanıcılara kabul ettirilmemelidir.

## 1. İşletmeci ve iletişim bilgileri

- İşletmeci / veri sorumlusu (kullanıcı beyanı): **Ahmet Bora Uncuoğlu (şahıs işletmesi)**
- Bildirilen adres: **Andifli Mahallesi, Beyhan Cenkci Caddesi, Bilal Akbah Sokak, No: 3, A Blok, No: 2, Kaş / Antalya**
- ATLAS destek ve KVKK başvuru e-postası: **borauncuoglu@hotmail.com**
- Resmî unvanın vergi kaydındaki birebir yazımı, adresin tebligat adresi niteliği ve e-posta kanalının işletme tarafından takip edildiği yayın öncesinde doğrulanmalıdır.

## 2. KVKK aydınlatma metni — taslak

### Veri sorumlusu
6698 sayılı Kişisel Verilerin Korunması Kanunu (“KVKK”) kapsamında veri sorumlusu, yukarıda bilgileri verilen Ahmet Bora Uncuoğlu şahıs işletmesidir. Bu kimlik bilgileri resmî kayıtla doğrulanmadan metin yayımlanmamalıdır.

### İşlenebilecek kişisel veriler
ATLAS'ın mevcut özellikleri ve kullanıcının tercihleri kapsamında aşağıdaki veri kategorileri işlenebilir:
- Hesap ve iletişim: e-posta, kullanıcı adı, görünen ad, profil bilgileri.
- Kullanıcı içerikleri: metin, fotoğraf, video, hikâye, yorum ve mesaj içerikleri.
- Sosyal etkileşim: takip ilişkileri, beğeniler, kaydetmeler, yorumlar, davet ve bildirim kayıtları.
- Güvenlik ve işlem kayıtları: oturum/kimlik doğrulama kayıtları, hata ve kötüye kullanım kayıtları.
- Konum tercihleri: kullanıcının seçtiği marina veya bölge ve keşif ayarları. Kesin/canlı konumun işlendiği varsayılmamalı; kod ve izinler ayrıca doğrulanmalıdır.
- Şikâyet ve moderasyon: kullanıcıların ilettiği şikâyetler ve bunların değerlendirilmesine ilişkin kayıtlar.

Bu liste, canlı sistemin tüm veri alanlarının ve logların teknik envanteri değildir. Yayın öncesinde Supabase Auth, veritabanı, Storage, barındırma, e-posta ve üçüncü taraf hizmetler birlikte denetlenmelidir.

### İşleme amaçları
Veriler; hesap oluşturma ve oturum açma, sosyal ağ özelliklerini sunma, içerikleri yayımlama ve saklama, mesajlaşma, bildirim, kullanıcı/işletme keşfi, davetlerin takibi, güvenlik ve kötüye kullanımın önlenmesi, destek taleplerinin yanıtlanması ve hukuki yükümlülüklerin yerine getirilmesi amaçlarıyla işlenebilir. Her amaç için uygun KVKK m.5/m.6 hukuki sebebi ayrı ayrı belirlenmelidir; bu taslak tek başına hukuki sebep tayin etmez.

### Toplama yöntemi ve aktarım
Veriler; kullanıcının doğrudan girdiği bilgiler, uygulama içi etkileşimler ve hizmetin teknik altyapısı aracılığıyla elektronik ortamda elde edilebilir. Mevcut teknik incelemede Supabase projesinin EU Central bölgesinde olduğu görülmüştür. Bu nedenle kişisel verilerin yurt dışına aktarımı, KVKK m.9 uyarınca uygun aktarım mekanizması ve sağlayıcı sözleşmeleri doğrulanmadan başlatılmış/uygun kabul edilmiş sayılmamalıdır. Alıcı grupları ve alt işleyenler kesinleştirilmeden bu bölüm yayımlanamaz.

### Saklama
Kesin saklama süreleri henüz belirlenmemiştir. Her veri kategorisi için amaçla sınırlı süre, yasal zorunluluklar, silme/yok etme/anonimleştirme takvimi ve yedeklerden silme yöntemi belirlenmelidir. Bu bilgiler tamamlanmadan süre taahhüdü verilmemelidir.

### İlgili kişi hakları ve başvuru
KVKK'nın 11. maddesinde belirtilen haklara ilişkin başvurular, kimlik doğrulaması ve güvenli başvuru prosedürü oluşturulduktan sonra **borauncuoglu@hotmail.com** adresine iletilebilir. Başvuruların alınması, kayda geçirilmesi ve yasal sürede yanıtlanması için operasyonel süreç kurulmalıdır. E-posta kanalının tek başına mevzuattaki tüm başvuru şekil şartlarını karşıladığı varsayılmamalıdır.

## 3. Gizlilik politikası — taslak

ATLAS, denizcilik topluluğunun kullanıcı profilleri ve kullanıcıların paylaşmayı seçtiği içerikler üzerinden etkileşim kurmasını sağlayan bir sosyal ağdır. Kullanıcılar profil bilgileri ve içeriklerinin görünürlüğünü uygulamada sunulan ayarlar ölçüsünde yönetmelidir. Her alanın varsayılan görünürlüğü, herkese açık içeriklerin erişimi ve arama motorları/bağlantılar üzerinden erişim davranışı yayın öncesinde test edilmelidir.

Fotoğraf ve gönderi medyası için mevcut Storage yapılandırmasında public bucket'lar; hikâye medyası için private bucket gözlemlenmiştir. Bu teknik yapılandırma tek başına tüm içeriklerin doğru yetkilendirildiğini kanıtlamaz. Kullanıcılar arası erişim testleri tamamlanmalıdır.

Kullanıcılar hukuka aykırı, başkasının haklarını ihlal eden, yanıltıcı, tehdit veya taciz içeren içerik paylaşmamalıdır. ATLAS, şikâyet ve engelleme işlevleri üzerinden bildirimleri değerlendirmeyi hedefler. Moderasyon ölçütleri, itiraz yolu ve müdahale süreleri operasyonel olarak tanımlanmalıdır.

Hesap silme, içeriklerin kaldırılması, mesaj kayıtlarının durumu ve yedeklerdeki silme süreleri henüz uçtan uca doğrulanmamıştır. Bu nedenle kullanıcılara otomatik ve anında tüm verilerin silineceği sözü verilmemelidir. Hesap silme akışı devreye alınmadan önce ilgili teknik süreç tamamlanmalıdır.

## 4. Kullanım koşulları — taslak

1. ATLAS'a üye olan kişi doğru ve güncel bilgiler vermeli, hesap güvenliğini korumalıdır.
2. Kullanıcı yalnızca paylaşma ve kullanma hakkına sahip olduğu içerikleri yüklemelidir. Başkalarının telif, marka, kişilik ve mahremiyet haklarına saygı göstermelidir.
3. Tehdit, taciz, nefret, dolandırıcılık, spam, sahte kimlik, izinsiz kişisel veri paylaşımı ve hukuka aykırı içerik yasaktır.
4. Kullanıcı, kendi hesabı üzerinden gerçekleştirilen işlemlerden ve paylaştığı içerikten sorumludur; bu hüküm işletmenin kanundan doğan sorumluluklarını ortadan kaldırmaz.
5. ATLAS, güvenlik veya topluluk kuralları ihlali şüphesinde içerikleri incelemek ve ölçülü tedbirler uygulamak için süreç oluşturacaktır. Uygulanacak yaptırımlar, bildirim ve itiraz mekanizması netleştirilmeden bu metin yürürlüğe konulmamalıdır.
6. Hizmetin kullanılabilirliği, bakım, kesinti, yedekleme ve veri kaybı süreçleri hakkında gerçek operasyonel kapasite doğrulanmadan garanti verilmez.
7. Ücretli özellikler veya reklamlar devreye alınırsa bunlara ilişkin fiyat, iptal, tüketici hakları ve ticari ileti şartları ayrıca düzenlenmelidir.
8. Bu koşulların yürürlük tarihi, değişiklik bildirimi, fesih ve uyuşmazlık hükümleri hukukçu tarafından tamamlanmalıdır.

## 5. Topluluk kuralları — taslak

- Diğer denizcilere saygılı davran; taciz, tehdit, ayrımcılık ve hedef göstermeye yer verme.
- Tekne, marina veya kişi konumlarını paylaşırken güvenlik ve mahremiyet risklerini gözet.
- Başkasına ait fotoğraf, video, rota, belge veya iletişim bilgisini izinsiz yayımlama.
- Sahte marina/işletme ilanı, dolandırıcılık, spam ve yanıltıcı güvenlik/denizcilik tavsiyeleri paylaşma.
- Tehlikeli veya hukuka aykırı faaliyetleri teşvik etme.
- İhlal gördüğünde uygulama içi şikâyet kanalını kullan; acil tehlikelerde ilgili resmî acil yardım birimlerine başvur.
- Engelleme ve şikâyet araçlarını kötüye kullanma; kasıtlı asılsız bildirim yapma.

## 6. Yayın öncesi zorunlu tamamlamalar

- [ ] Resmî vergi kaydındaki işletme unvanı ve adres doğrulansın.
- [ ] Supabase Auth, tüm tablolar, Storage, e-posta, barındırma ve loglar için veri envanteri çıkarılsın.
- [ ] KVKK m.5/m.6 hukuki sebepleri ve aydınlatma amaçları veri bazında eşleştirilsin.
- [ ] EU Central ve tüm alt işleyenler için KVKK m.9 aktarım mekanizması ve sözleşmeler hukukçu tarafından doğrulansın.
- [ ] VERBİS yükümlülüğü/istisnası değerlendirilsin.
- [ ] Saklama-imha süreleri, yedek silme ve veri ihlali prosedürü yazılsın.
- [ ] Hesap silme ve ilgili kişi başvuru süreci uygulanıp test edilsin.
- [ ] Çerez/SDK/analitik taraması ve gerekiyorsa tercih mekanizması tamamlansın.
- [ ] İçerik görünürlüğü, mesajlar, engelleme, şikâyet ve yönetici erişimleri iki gerçek hesapla test edilsin.
- [ ] Hukukçu incelemesi ve mobil uçtan uca testlerden sonra metinlerin sürümü/tarihi belirlenip uygulamaya bağlansın.

**Yayın kararı:** Bu dosya iç taslaktır. Uygulamaya kullanıcı onayı kutusu olarak eklenmemeli ve “tam uyumlu” şeklinde sunulmamalıdır.