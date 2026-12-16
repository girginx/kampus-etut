require "test_helper"

class DuyuruTest < ActionDispatch::IntegrationTest
  test "bölüm yetkilisi kendi bölümüne duyuru yazar" do
    giris_yap "ayse.demir@kampus.edu.tr"
    assert_difference("Duyuru.count") do
      post duyurular_path, params: { duyuru: { bolum_id: 1, baslik: "Test", icerik: "İçerik" } }
    end
  end

  test "bölüm yetkilisi başka bölüme duyuru yazamaz" do
    giris_yap "ayse.demir@kampus.edu.tr"
    assert_no_difference("Duyuru.count") do
      post duyurular_path, params: { duyuru: { bolum_id: 3, baslik: "Test", icerik: "İçerik" } }
    end
  end

  test "öğrenci duyuru yazamaz" do
    giris_yap "mehmet.yilmaz@ogr.kampus.edu.tr"
    assert_no_difference("Duyuru.count") do
      post duyurular_path, params: { duyuru: { bolum_id: 1, baslik: "Test", icerik: "İçerik" } }
    end
  end

  test "CSRF token'ı olmayan form isteği reddedilir" do
    ActionController::Base.allow_forgery_protection = true
    post giris_path, params: { email: "mehmet.yilmaz@ogr.kampus.edu.tr", sifre: SIFRE }
    assert_response :unprocessable_entity
  ensure
    ActionController::Base.allow_forgery_protection = false
  end
end
