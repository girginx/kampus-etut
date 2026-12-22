module ApplicationHelper
  RENKLER = %w[mercan mor deniz turuncu yesil pembe].freeze

  def ders_rengi(ders_id)
    "tema-#{RENKLER[ders_id.to_i % RENKLER.size]}"
  end

  def avatar(kullanici, boyut: "")
    harfler = "#{kullanici.ad[0]}#{kullanici.soyad[0]}".upcase
    content_tag(:span, harfler, class: "avatar #{boyut} #{ders_rengi(kullanici.id)}", title: kullanici.tam_ad)
  end
end
