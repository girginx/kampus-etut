# Kampüs Etüt ve Çalışma Grubu Sistemi

Öğrencilerin derslere göre çalışma grubu kurup gruplara katılabildiği, çalışma oturumları planlayabildiği ve
hangi derslerde daha çok grup olduğunu görebildiği bir web uygulaması.

**Web Programlama ve Veritabanı Sistemleri** dersi dönem projesi (Proje No. 16).

| | |
|---|---|
| Hazırlayan | Muhammet Girgin · 220304006 |
| Teknolojiler | Ruby on Rails 8 · PostgreSQL (Neon) · Active Record (ORM) · Bootstrap 5 · bcrypt |
| Canlı adres | https://kampus-etut.onrender.com |
| Maskot | Baykuş maskot; Google Gemini ile üretilen görsellerden kesildi (`app/assets/images/maskot/`) |

## Ne yapıyor?

- **Kayıt / giriş / çıkış.** Şifreler bcrypt ile hashlenir; giriş durumu şifreli session çerezinde tutulur.
- **Roller:** öğrenci, bölüm yetkilisi, admin. Grubu kuran öğrenci o grubun **yöneticisi** olur.
- **Çalışma grupları (CRUD):** derse bağlı grup kurma, düzenleme, arşivleme, silme; derse ve ada göre arama.
- **Üyelik akışı:** öğrenci katılma talebi gönderir (`beklemede`), yönetici onaylar ya da reddeder. Kapasite
  doluysa onay veritabanı tarafından reddedilir.
- **Çalışma oturumları (CRUD):** tarih, saat ve konumla oturum planlama. Aynı grubun saatleri çakışan iki
  oturumu olamaz. Yalnızca grubun onaylı üyeleri oturuma katılabilir; yönetici yoklama girer.
- **Haftalık takvim:** öğrencinin onaylı üyesi olduğu grupların oturumlarından otomatik oluşur.
- **Bölüm duyuruları (CRUD):** bölüm yetkilisi yalnızca kendi bölümüne duyuru yazar.
- **Dersler (CRUD):** admin ve bölüm yetkilisi (kendi bölümü için) yönetir.
- **İstatistik:** en çok çalışma grubu olan dersler (JOIN + GROUP BY) ve oturum katılım oranları.
- **REST API:** `/api/groups` ve `/api/sessions` (aşağıda).

## Veritabanı

8 tablo, 12 yabancı anahtar, 2 çoka-çok ilişki. ER diyagramı: [`docs/er_diyagrami.png`](docs/er_diyagrami.png)

| Tablo | İçerik |
|---|---|
| `bolum` | Bölümler |
| `kullanici` | Hesaplar, rol, bcrypt şifre hash'i |
| `ders` | Bölümlerin dersleri |
| `calisma_grubu` | Derse bağlı çalışma grubu, kapasite |
| `grup_uyesi` | kullanici N:N calisma_grubu — üyelik durumu ve grup içi rol (bileşik PK) |
| `calisma_oturumu` | Planlanan çalışma seansı |
| `oturum_katilim` | kullanici N:N calisma_oturumu — katılım / yoklama (bileşik PK) |
| `duyuru` | Bölüm duyuruları |

İş kuralları yalnızca uygulama kodunda değil veritabanında da zorunludur
([`db/sql/01_schema.sql`](db/sql/01_schema.sql)):

| Kural | Mekanizma |
|---|---|
| Onaylı üye sayısı kapasiteyi aşamaz | Trigger `fn_kapasite_kontrol` (+ uygulamada `with_lock` transaction'ı) |
| Oturuma yalnızca grubun onaylı üyesi katılır | Trigger `fn_katilim_uyelik_kontrol` |
| Aynı grubun oturumları çakışamaz | `EXCLUDE USING gist` kısıtı |
| Bölüm yetkilisi yalnızca kendi bölümüne duyuru yazar | Trigger `fn_duyuru_yetki_kontrol` |
| Grup başına tek yönetici | Kısmi UNIQUE index |
| Biçim / değer kuralları | CHECK (rol, durum, e-posta, kapasite 2–30, bitiş > başlangıç) |

## Güvenlik önlemleri

| Konu | Uygulama |
|---|---|
| Şifre hashleme | `BCrypt::Password.create` (cost 12); düz şifre hiçbir yerde saklanmaz (`app/models/kullanici.rb`) |
| Session yönetimi | Rails'in şifreli + imzalı session çerezi (HttpOnly, canlıda Secure); girişte ve çıkışta `reset_session` (session fixation'a karşı) |
| Yetkilendirme | Her controller'da rol / sahiplik kontrolü (`before_action`); kayıt olan herkes `ogrenci` olur, `rol` parametresi kabul edilmez |
| SQL Injection | Tüm sorgular Active Record ile parametreli; arama `where("ad ILIKE ?", ...)` + `sanitize_sql_like` |
| XSS | ERB çıktıları otomatik kaçışlanır; Content-Security-Policy satır içi script'i engeller |
| CSRF | `protect_from_forgery with: :exception`; her formda `authenticity_token` |
| HTTPS | Canlıda `force_ssl` + HSTS |
| Girdi doğrulama | Model validasyonları + strong parameters + veritabanı CHECK kısıtları |

## REST API

Okuma uçları herkese açıktır. Yazma uçları HTTP Basic kimlik doğrulaması ister (kullanıcının e-posta ve şifresi).

| Metot | Adres | Açıklama | Durum kodları |
|---|---|---|---|
| GET | `/api/groups` | Aktif gruplar (`?ders=BIL301` ile filtre) | 200 |
| GET | `/api/groups/:id` | Grup detayı ve oturumları | 200, 404 |
| POST | `/api/groups` | Grup oluştur | 201, 401, 422 |
| PATCH | `/api/groups/:id` | Grubu güncelle (yönetici/admin) | 200, 401, 403, 422 |
| DELETE | `/api/groups/:id` | Grubu sil (yönetici/admin) | 204, 401, 403 |
| GET | `/api/sessions` | Yaklaşan oturumlar (`?group_id=1` ile filtre) | 200 |
| GET | `/api/sessions/:id` | Oturum detayı ve katılım sayıları | 200, 404 |

```bash
curl https://kampus-etut.onrender.com/api/groups?ders=BIL301

curl -u elif.sahin@ogr.kampus.edu.tr:Demo1234! -H "Content-Type: application/json" \
     -d '{"group":{"ders_id":1,"ad":"API ile kurulan grup","kapasite":5}}' \
     https://kampus-etut.onrender.com/api/groups
```

## Kendi bilgisayarında çalıştırma

Gerekenler: Ruby 3.3, PostgreSQL 14+.

```bash
git clone https://github.com/girginx/kampus-etut.git
cd kampus-etut
bundle install
bin/rails db:create db:migrate db:seed   # şemayı ve örnek veriyi kurar
bin/rails server                          # http://localhost:3000
bin/rails test                            # 27 entegrasyon testi
```

Demo hesaplar (şifre `Demo1234!`): `mehmet.yilmaz@ogr.kampus.edu.tr` (öğrenci, grup yöneticisi),
`ayse.demir@kampus.edu.tr` (bölüm yetkilisi), `admin@kampus.edu.tr` (admin).

## Canlıya alma (Render + Neon)

1. Neon'da bir PostgreSQL veritabanı oluştur, bağlantı adresini (`postgresql://...`) kopyala.
2. Render'da **New → Blueprint** ile bu depoyu seç; `render.yaml` okunur.
3. `DATABASE_URL` değerine Neon bağlantı adresini gir. `SECRET_KEY_BASE` otomatik üretilir.
4. Her açılışta `db:migrate` ve `db:seed` çalışır: şema yoksa kurulur, veri yoksa örnek veri yüklenir.

## Klasör yapısı

```
app/models/        Active Record modelleri (Türkçe tablo adlarıyla)
app/controllers/   Sayfa controller'ları, admin/ ve api/
app/views/         ERB + Bootstrap şablonları
db/sql/            01_schema.sql (şema), 02_seed.sql (örnek veri), 03_demo_sorgulari.sql
db/migrate/        Şemayı uygulamaya taşıyan migration
docs/              ER diyagramı
test/integration/  Giriş, grup, oturum, duyuru, güvenlik ve API testleri
```

## Bilinen eksikler

- Oturum konumu serbest metin; ayrı bir "etüt odası" tablosu olmadığı için iki farklı grubun aynı odaya aynı
  saatte oturum koyması engellenmiyor (çakışma kontrolü grup içinde).
- Bir öğrencinin farklı gruplardaki çakışan oturumlara katılması engellenmiyor.
- Öğrencinin aldığı dersler tutulmuyor; almadığı dersin grubuna da katılabiliyor.
- E-posta bildirimi ve şifre sıfırlama yok.
- API kimlik doğrulaması token yerine HTTP Basic ile yapılıyor (HTTPS üzerinde).
