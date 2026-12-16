# Şifre düz metin olarak asla saklanmaz: bcrypt ile hashlenip sifre_hash sütununa yazılır.
class Kullanici < ApplicationRecord
  self.table_name = "kullanici"
  ROLLER = %w[ogrenci bolum_yetkilisi admin].freeze
  ROL_ADLARI = { "ogrenci" => "Öğrenci", "bolum_yetkilisi" => "Bölüm yetkilisi", "admin" => "Admin" }.freeze

  belongs_to :bolum
  has_many :uyelikler, class_name: "GrupUyesi", dependent: :destroy
  has_many :gruplar, through: :uyelikler, source: :grup
  has_many :olusturdugu_gruplar, class_name: "CalismaGrubu", foreign_key: :olusturan_id, dependent: :restrict_with_error
  has_many :katilimlar, class_name: "OturumKatilim", dependent: :destroy

  attr_accessor :sifre, :sifre_tekrar

  before_validation { self.email = email.to_s.strip.downcase }
  validates :ad, :soyad, presence: true, length: { maximum: 60 }
  validates :email, presence: true, uniqueness: true, length: { maximum: 160 },
                    format: { with: /\A[^@\s]+@[^@\s]+\.[^@\s]+\z/, message: "geçerli bir e-posta adresi olmalı" }
  validates :rol, inclusion: { in: ROLLER }
  validates :sifre, length: { minimum: 8, message: "en az 8 karakter olmalı" }, if: -> { new_record? || sifre.present? }
  validate :sifreler_eslesmeli, if: -> { sifre.present? }

  before_save :sifreyi_hashle, if: -> { sifre.present? }

  def self.giris_yap(email, sifre)
    kullanici = find_by(email: email.to_s.strip.downcase)
    kullanici if kullanici&.sifre_dogru_mu?(sifre)
  end

  def sifre_dogru_mu?(aday)
    BCrypt::Password.new(sifre_hash) == aday.to_s
  rescue BCrypt::Errors::InvalidHash
    false
  end

  def tam_ad = "#{ad} #{soyad}"
  def admin? = rol == "admin"
  def bolum_yetkilisi? = rol == "bolum_yetkilisi"
  def rol_adi = ROL_ADLARI[rol]

  def onayli_uye_mi?(grup)
    uyelikler.exists?(grup_id: grup.id, durum: "onaylandi")
  end

  def yonetici_mi?(grup)
    uyelikler.exists?(grup_id: grup.id, rol: "yonetici")
  end

  def duyuru_yazabilir_mi?(bolum_id)
    admin? || (bolum_yetkilisi? && self.bolum_id == bolum_id.to_i)
  end

  private

  def sifreler_eslesmeli
    errors.add(:sifre_tekrar, "şifreyle aynı olmalı") if sifre_tekrar && sifre != sifre_tekrar
  end

  def sifreyi_hashle
    self.sifre_hash = BCrypt::Password.create(sifre)
  end
end
