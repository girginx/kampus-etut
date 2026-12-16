class Ders < ApplicationRecord
  self.table_name = "ders"
  DONEMLER = { "guz" => "Güz", "bahar" => "Bahar", "yaz" => "Yaz" }.freeze

  belongs_to :bolum
  has_many :gruplar, class_name: "CalismaGrubu", dependent: :restrict_with_error

  validates :kod, presence: true, uniqueness: true, length: { maximum: 20 }
  validates :ad, presence: true, length: { maximum: 150 }
  validates :donem, inclusion: { in: DONEMLER.keys }

  def etiket = "#{kod} · #{ad}"
end
