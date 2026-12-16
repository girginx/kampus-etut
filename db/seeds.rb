# Örnek (sentetik) veri. Tüm demo hesaplarının şifresi: Demo1234!
# Veritabanında zaten bölüm varsa hiçbir şey yapmaz.
if Bolum.exists?
  puts "Örnek veri zaten yüklü, atlandı."
else
  baglanti = ActiveRecord::Base.connection
  baglanti.execute(File.read(Rails.root.join("db/sql/02_seed.sql")))
  baglanti.execute("SET TIME ZONE 'UTC'") # seed dosyası saat dilimini değiştirir; Rails UTC bekler
  puts "Örnek veri yüklendi."
end
