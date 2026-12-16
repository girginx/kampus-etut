class CalismaGrubu < ApplicationRecord
  self.table_name = "calisma_grubu"

  belongs_to :ders
  belongs_to :olusturan, class_name: "Kullanici"
  has_many :uyelikler, class_name: "GrupUyesi", foreign_key: :grup_id, dependent: :destroy
  has_many :oturumlar, class_name: "CalismaOturumu", foreign_key: :grup_id, dependent: :destroy

  validates :ad, presence: true, length: { maximum: 120 }, uniqueness: { scope: :ders_id, message: "bu derste zaten kullanılıyor" }
  validates :kapasite, numericality: { only_integer: true, greater_than_or_equal_to: 2, less_than_or_equal_to: 30 }
  validates :durum, inclusion: { in: %w[aktif arsiv] }

  scope :aktif, -> { where(durum: "aktif") }

  def onayli_uyeler = uyelikler.where(durum: "onaylandi")
  def bekleyenler = uyelikler.where(durum: "beklemede")
  def onayli_uye_sayisi = onayli_uyeler.count
  def dolu_mu? = onayli_uye_sayisi >= kapasite
  def yonetici = uyelikler.find_by(rol: "yonetici")&.kullanici

  # Grubu kuran kişi aynı transaction içinde yönetici ve onaylı üye olarak eklenir.
  def self.olustur_ve_yonetici_ata!(nitelikler, kullanici)
    transaction do
      grup = create!(nitelikler.merge(olusturan: kullanici))
      grup.uyelikler.create!(kullanici: kullanici, rol: "yonetici", durum: "onaylandi", karar_tarihi: Time.current)
      grup
    end
  end
end
