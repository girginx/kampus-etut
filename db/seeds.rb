if Bolum.exists?
  puts "Örnek veri zaten yüklü, atlandı."
else
  baglanti = ActiveRecord::Base.connection
  baglanti.execute(File.read(Rails.root.join("db/sql/02_seed.sql")))
  baglanti.execute("SET TIME ZONE 'UTC'")
  puts "Örnek veri yüklendi."
end
