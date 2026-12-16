class Duyuru < ApplicationRecord
  self.table_name = "duyuru"

  belongs_to :bolum
  belongs_to :yazar, class_name: "Kullanici"

  validates :baslik, presence: true, length: { maximum: 150 }
  validates :icerik, presence: true

  scope :yeniden_eskiye, -> { order(yayin_tarihi: :desc) }
end
