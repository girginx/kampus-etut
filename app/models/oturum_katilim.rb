# kullanici N:N calisma_oturumu bağlantı tablosu. Bileşik birincil anahtar: (oturum_id, kullanici_id)
class OturumKatilim < ApplicationRecord
  self.table_name = "oturum_katilim"
  self.primary_key = [:oturum_id, :kullanici_id]
  DURUMLAR = { "katilacak" => "Katılacak", "katildi" => "Katıldı", "gelmedi" => "Gelmedi" }.freeze

  belongs_to :oturum, class_name: "CalismaOturumu"
  belongs_to :kullanici

  validates :durum, inclusion: { in: DURUMLAR.keys }

  def durum_adi = DURUMLAR[durum]
end
