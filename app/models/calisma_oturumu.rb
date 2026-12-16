class CalismaOturumu < ApplicationRecord
  self.table_name = "calisma_oturumu"
  DURUMLAR = { "planlandi" => "Planlandı", "tamamlandi" => "Tamamlandı", "iptal" => "İptal" }.freeze

  belongs_to :grup, class_name: "CalismaGrubu"
  belongs_to :olusturan, class_name: "Kullanici"
  has_many :katilimlar, class_name: "OturumKatilim", foreign_key: :oturum_id, dependent: :destroy

  validates :konu, presence: true, length: { maximum: 150 }
  validates :konum, presence: true, length: { maximum: 150 }
  validates :baslangic, :bitis, presence: true
  validates :durum, inclusion: { in: DURUMLAR.keys }
  validate :zaman_araligi_gecerli

  scope :yaklasan, -> { where(durum: "planlandi").where("baslangic >= ?", Time.current).order(:baslangic) }

  def durum_adi = DURUMLAR[durum]

  private

  def zaman_araligi_gecerli
    return if baslangic.blank? || bitis.blank?
    errors.add(:bitis, "başlangıçtan sonra olmalı") if bitis <= baslangic
    errors.add(:bitis, "oturum en fazla 6 saat sürebilir") if bitis - baslangic > 6.hours
  end
end
