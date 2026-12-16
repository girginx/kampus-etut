require "test_helper"

class OturumAkisiTest < ActionDispatch::IntegrationTest
  test "onaylı üye oturum planlar ve otomatik katılımcı olur" do
    giris_yap "zeynep.kaya@ogr.kampus.edu.tr"
    bas = 10.days.from_now.change(hour: 10)
    post grup_oturumlar_path(1), params: { calisma_oturumu: { konu: "Tekrar", konum: "B-101", baslangic: bas, bitis: bas + 2.hours } }
    oturum = CalismaOturumu.find_by!(konu: "Tekrar")
    assert_redirected_to oturum_path(oturum)
    assert oturum.katilimlar.exists?(kullanici_id: 5)
  end

  test "aynı grubun çakışan oturumu reddedilir" do
    giris_yap "mehmet.yilmaz@ogr.kampus.edu.tr"
    mevcut = CalismaOturumu.find(2)
    post grup_oturumlar_path(1), params: { calisma_oturumu: { konu: "Çakışan", konum: "B-101",
                                                              baslangic: mevcut.baslangic + 1.hour, bitis: mevcut.bitis + 1.hour } }
    assert_response :unprocessable_entity
    assert_includes response.body, "aynı saatlerde başka bir oturumu var"
  end

  test "grup üyesi olmayan öğrenci oturuma katılamaz" do
    giris_yap "burak.celik@ogr.kampus.edu.tr"
    post katil_oturum_path(2)
    assert_includes flash[:alert], "onaylı üyesi değil"
  end
end
