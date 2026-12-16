class Bolum < ApplicationRecord
  self.table_name = "bolum"

  has_many :kullanicilar, class_name: "Kullanici", dependent: :restrict_with_error
  has_many :dersler, class_name: "Ders", dependent: :restrict_with_error
  has_many :duyurular, class_name: "Duyuru", dependent: :destroy

  validates :ad, presence: true, uniqueness: true, length: { maximum: 120 }
  validates :fakulte, presence: true, length: { maximum: 120 }
end
