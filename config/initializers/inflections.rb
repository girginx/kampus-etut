# Türkçe kaynak adları için tekil/çoğul eşleşmeleri (rota yardımcıları: grup_path, gruplar_path ...)
ActiveSupport::Inflector.inflections(:en) do |inflect|
  inflect.irregular "grup", "gruplar"
  inflect.irregular "oturum", "oturumlar"
  inflect.irregular "duyuru", "duyurular"
  inflect.irregular "ders", "dersler"
  inflect.irregular "kullanici", "kullanicilar"
  inflect.irregular "uyelik", "uyelikler"
end
