CREATE EXTENSION IF NOT EXISTS btree_gist;

CREATE TABLE bolum (
    id          SERIAL PRIMARY KEY,
    ad          VARCHAR(120) NOT NULL UNIQUE,
    fakulte     VARCHAR(120) NOT NULL
);

CREATE TABLE kullanici (
    id                SERIAL PRIMARY KEY,
    bolum_id          INT          NOT NULL REFERENCES bolum(id) ON DELETE RESTRICT,
    ad                VARCHAR(60)  NOT NULL,
    soyad             VARCHAR(60)  NOT NULL,
    email             VARCHAR(160) NOT NULL UNIQUE
                      CHECK (email ~* '^[^@\s]+@[^@\s]+\.[^@\s]+$'),
    sifre_hash        VARCHAR(255) NOT NULL,
    rol               VARCHAR(20)  NOT NULL DEFAULT 'ogrenci'
                      CHECK (rol IN ('ogrenci', 'bolum_yetkilisi', 'admin')),
    olusturma_tarihi  TIMESTAMPTZ  NOT NULL DEFAULT now()
);

CREATE TABLE ders (
    id        SERIAL PRIMARY KEY,
    bolum_id  INT          NOT NULL REFERENCES bolum(id) ON DELETE RESTRICT,
    kod       VARCHAR(20)  NOT NULL UNIQUE,
    ad        VARCHAR(150) NOT NULL,
    donem     VARCHAR(10)  NOT NULL CHECK (donem IN ('guz', 'bahar', 'yaz'))
);

CREATE TABLE calisma_grubu (
    id                SERIAL PRIMARY KEY,
    ders_id           INT          NOT NULL REFERENCES ders(id) ON DELETE RESTRICT,
    olusturan_id      INT          NOT NULL REFERENCES kullanici(id) ON DELETE RESTRICT,
    ad                VARCHAR(120) NOT NULL,
    aciklama          TEXT,
    kapasite          SMALLINT     NOT NULL DEFAULT 8 CHECK (kapasite BETWEEN 2 AND 30),
    durum             VARCHAR(10)  NOT NULL DEFAULT 'aktif' CHECK (durum IN ('aktif', 'arsiv')),
    olusturma_tarihi  TIMESTAMPTZ  NOT NULL DEFAULT now(),
    UNIQUE (ders_id, ad)
);

CREATE TABLE grup_uyesi (
    grup_id        INT         NOT NULL REFERENCES calisma_grubu(id) ON DELETE CASCADE,
    kullanici_id   INT         NOT NULL REFERENCES kullanici(id)     ON DELETE CASCADE,
    rol            VARCHAR(10) NOT NULL DEFAULT 'uye'       CHECK (rol IN ('yonetici', 'uye')),
    durum          VARCHAR(12) NOT NULL DEFAULT 'beklemede'
                   CHECK (durum IN ('beklemede', 'onaylandi', 'reddedildi', 'ayrildi')),
    basvuru_tarihi TIMESTAMPTZ NOT NULL DEFAULT now(),
    karar_tarihi   TIMESTAMPTZ,
    PRIMARY KEY (grup_id, kullanici_id),
    CHECK (rol = 'uye' OR durum = 'onaylandi')
);

CREATE UNIQUE INDEX ux_grup_tek_yonetici ON grup_uyesi (grup_id) WHERE rol = 'yonetici';

CREATE TABLE calisma_oturumu (
    id            SERIAL PRIMARY KEY,
    grup_id       INT          NOT NULL REFERENCES calisma_grubu(id) ON DELETE CASCADE,
    olusturan_id  INT          NOT NULL REFERENCES kullanici(id) ON DELETE RESTRICT,
    konu          VARCHAR(150) NOT NULL,
    baslangic     TIMESTAMPTZ  NOT NULL,
    bitis         TIMESTAMPTZ  NOT NULL,
    konum         VARCHAR(150) NOT NULL,
    durum         VARCHAR(10)  NOT NULL DEFAULT 'planlandi'
                  CHECK (durum IN ('planlandi', 'tamamlandi', 'iptal')),
    CHECK (bitis > baslangic),
    CHECK (bitis - baslangic <= INTERVAL '6 hours'),
    EXCLUDE USING gist (
        grup_id WITH =,
        tstzrange(baslangic, bitis) WITH &&
    ) WHERE (durum <> 'iptal')
);

CREATE TABLE oturum_katilim (
    oturum_id     INT         NOT NULL REFERENCES calisma_oturumu(id) ON DELETE CASCADE,
    kullanici_id  INT         NOT NULL REFERENCES kullanici(id)       ON DELETE CASCADE,
    durum         VARCHAR(10) NOT NULL DEFAULT 'katilacak'
                  CHECK (durum IN ('katilacak', 'katildi', 'gelmedi')),
    kayit_tarihi  TIMESTAMPTZ NOT NULL DEFAULT now(),
    PRIMARY KEY (oturum_id, kullanici_id)
);

CREATE TABLE duyuru (
    id            SERIAL PRIMARY KEY,
    bolum_id      INT          NOT NULL REFERENCES bolum(id)     ON DELETE CASCADE,
    yazar_id      INT          NOT NULL REFERENCES kullanici(id) ON DELETE RESTRICT,
    baslik        VARCHAR(150) NOT NULL,
    icerik        TEXT         NOT NULL,
    yayin_tarihi  TIMESTAMPTZ  NOT NULL DEFAULT now()
);

CREATE OR REPLACE FUNCTION fn_kapasite_kontrol() RETURNS trigger AS $$
DECLARE
    v_kapasite SMALLINT;
    v_onayli   INT;
BEGIN
    IF NEW.durum = 'onaylandi' AND (TG_OP = 'INSERT' OR OLD.durum <> 'onaylandi') THEN
        SELECT kapasite INTO v_kapasite FROM calisma_grubu WHERE id = NEW.grup_id FOR UPDATE;
        SELECT count(*) INTO v_onayli
          FROM grup_uyesi
         WHERE grup_id = NEW.grup_id AND durum = 'onaylandi';
        IF v_onayli >= v_kapasite THEN
            RAISE EXCEPTION 'Grup kapasitesi dolu (% / %)', v_onayli, v_kapasite
                  USING ERRCODE = 'check_violation';
        END IF;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_kapasite_kontrol
BEFORE INSERT OR UPDATE OF durum ON grup_uyesi
FOR EACH ROW EXECUTE FUNCTION fn_kapasite_kontrol();

CREATE OR REPLACE FUNCTION fn_katilim_uyelik_kontrol() RETURNS trigger AS $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
          FROM calisma_oturumu o
          JOIN grup_uyesi gu ON gu.grup_id = o.grup_id
         WHERE o.id = NEW.oturum_id
           AND gu.kullanici_id = NEW.kullanici_id
           AND gu.durum = 'onaylandi'
    ) THEN
        RAISE EXCEPTION 'Kullanıcı % bu oturumun grubunun onaylı üyesi değil', NEW.kullanici_id
              USING ERRCODE = 'foreign_key_violation';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_katilim_uyelik_kontrol
BEFORE INSERT OR UPDATE ON oturum_katilim
FOR EACH ROW EXECUTE FUNCTION fn_katilim_uyelik_kontrol();

CREATE OR REPLACE FUNCTION fn_duyuru_yetki_kontrol() RETURNS trigger AS $$
DECLARE
    v_rol   VARCHAR(20);
    v_bolum INT;
BEGIN
    SELECT rol, bolum_id INTO v_rol, v_bolum FROM kullanici WHERE id = NEW.yazar_id;
    IF v_rol = 'admin' THEN
        RETURN NEW;
    ELSIF v_rol = 'bolum_yetkilisi' AND v_bolum = NEW.bolum_id THEN
        RETURN NEW;
    END IF;
    RAISE EXCEPTION 'Kullanıcı % bu bölüme duyuru yayınlama yetkisine sahip değil', NEW.yazar_id
          USING ERRCODE = 'insufficient_privilege';
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_duyuru_yetki_kontrol
BEFORE INSERT OR UPDATE ON duyuru
FOR EACH ROW EXECUTE FUNCTION fn_duyuru_yetki_kontrol();

CREATE INDEX ix_kullanici_bolum      ON kullanici (bolum_id);
CREATE INDEX ix_ders_bolum           ON ders (bolum_id);
CREATE INDEX ix_grup_ders            ON calisma_grubu (ders_id);
CREATE INDEX ix_uye_kullanici_durum  ON grup_uyesi (kullanici_id, durum);
CREATE INDEX ix_oturum_grup_zaman    ON calisma_oturumu (grup_id, baslangic);
CREATE INDEX ix_katilim_kullanici    ON oturum_katilim (kullanici_id);
CREATE INDEX ix_duyuru_bolum_tarih   ON duyuru (bolum_id, yayin_tarihi DESC);
