module ApplicationHelper
  RENKLER = %w[mercan mor deniz turuncu yesil pembe].freeze

  # Her derse sabit bir renk teması verir (kartların üst bandı için).
  def ders_rengi(ders_id)
    "tema-#{RENKLER[ders_id.to_i % RENKLER.size]}"
  end

  # Kullanıcı adından baş harfli yuvarlak avatar.
  def avatar(kullanici, boyut: "")
    harfler = "#{kullanici.ad[0]}#{kullanici.soyad[0]}".upcase
    content_tag(:span, harfler, class: "avatar #{boyut} #{ders_rengi(kullanici.id)}", title: kullanici.tam_ad)
  end
end
