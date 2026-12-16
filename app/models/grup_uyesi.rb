# kullanici N:N calisma_grubu bağlantı tablosu. Bileşik birincil anahtar: (grup_id, kullanici_id)
class GrupUyesi < ApplicationRecord
  self.table_name = "grup_uyesi"
  self.primary_key = [:grup_id, :kullanici_id]
  DURUMLAR = { "beklemede" => "Beklemede", "onaylandi" => "Onaylandı", "reddedildi" => "Reddedildi", "ayrildi" => "Ayrıldı" }.freeze

  belongs_to :grup, class_name: "CalismaGrubu"
  belongs_to :kullanici

  validates :rol, inclusion: { in: %w[yonetici uye] }
  validates :durum, inclusion: { in: DURUMLAR.keys }

  def durum_adi = DURUMLAR[durum]
end
