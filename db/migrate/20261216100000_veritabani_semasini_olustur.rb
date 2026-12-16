# Aşama 2'de PostgreSQL'de tasarlanan şemayı (db/sql/01_schema.sql) uygulamaya taşır.
# Tablolar, PK/FK, CHECK, UNIQUE, EXCLUDE kısıtı, trigger'lar ve index'ler bu dosyadadır.
# Şema veritabanında zaten varsa (örn. Neon'da elle kurulmuşsa) tekrar oluşturulmaz.
class VeritabaniSemasiniOlustur < ActiveRecord::Migration[8.0]
  TABLOLAR = %w[duyuru oturum_katilim calisma_oturumu grup_uyesi calisma_grubu ders kullanici bolum].freeze

  def up
    return if table_exists?(:kullanici)

    say_with_time("db/sql/01_schema.sql çalıştırılıyor") do
      connection.execute(File.read(Rails.root.join("db/sql/01_schema.sql")))
    end
  end

  def down
    TABLOLAR.each { |t| execute "DROP TABLE IF EXISTS #{t} CASCADE" }
    %w[fn_kapasite_kontrol fn_katilim_uyelik_kontrol fn_duyuru_yetki_kontrol].each do |f|
      execute "DROP FUNCTION IF EXISTS #{f}() CASCADE"
    end
  end
end
