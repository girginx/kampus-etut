require "test_helper"

class KimlikDogrulamaTest < ActionDispatch::IntegrationTest
  test "giriş yapmadan panele girilemez" do
    get root_path
    assert_redirected_to giris_path
  end

  test "yanlış şifreyle giriş reddedilir" do
    post giris_path, params: { email: "mehmet.yilmaz@ogr.kampus.edu.tr", sifre: "yanlis" }
    assert_response :unprocessable_entity
  end

  test "kayıt olan kullanıcı öğrenci rolü alır ve şifresi hashlenir" do
    post kayit_path, params: { kullanici: { ad: "Test", soyad: "Kişi", email: "test@ogr.kampus.edu.tr", bolum_id: 1,
                                            sifre: "GucluSifre1", sifre_tekrar: "GucluSifre1", rol: "admin" } }
    assert_redirected_to root_path
    k = Kullanici.find_by!(email: "test@ogr.kampus.edu.tr")
    assert_equal "ogrenci", k.rol, "rol parametresi yok sayılmalı"
    assert k.sifre_hash.start_with?("$2a$"), "şifre bcrypt ile saklanmalı"
    refute_includes k.sifre_hash, "GucluSifre1"
  end

  test "çıkış yapınca oturum kapanır" do
    giris_yap "mehmet.yilmaz@ogr.kampus.edu.tr"
    delete cikis_path
    get root_path
    assert_redirected_to giris_path
  end

  test "admin yönetim paneline girer, öğrenci giremez" do
    giris_yap "admin@kampus.edu.tr"
    get admin_root_path
    assert_response :success
    assert_select "h1", "Yönetim paneli"
    delete cikis_path
    giris_yap "mehmet.yilmaz@ogr.kampus.edu.tr"
    get admin_root_path
    assert_response :redirect
  end

  test "öğrenci admin sayfasına giremez" do
    giris_yap "mehmet.yilmaz@ogr.kampus.edu.tr"
    get admin_kullanicilar_path
    assert_response :redirect
    assert_equal "Bu işlem için yetkiniz yok.", flash[:alert]
  end
end
