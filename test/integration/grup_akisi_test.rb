require "test_helper"

class GrupAkisiTest < ActionDispatch::IntegrationTest
  test "grubu kuran kişi yönetici olur" do
    giris_yap "elif.sahin@ogr.kampus.edu.tr"
    post gruplar_path, params: { calisma_grubu: { ders_id: 1, ad: "Yeni Grup", kapasite: 4 } }
    grup = CalismaGrubu.find_by!(ad: "Yeni Grup")
    assert_redirected_to grup_path(grup)
    assert_equal "Elif Şahin", grup.yonetici.tam_ad
  end

  test "başvuru beklemede açılır, yönetici onaylar" do
    giris_yap "selin.aydin@ogr.kampus.edu.tr"
    post basvur_grup_path(3)
    assert_equal "beklemede", GrupUyesi.find([3, 9]).durum

    delete cikis_path
    giris_yap "can.ozturk@ogr.kampus.edu.tr" # grup 3'ün yöneticisi
    patch grup_uyelik_path(3, 9), params: { karar: "onaylandi" }
    assert_equal "onaylandi", GrupUyesi.find([3, 9]).durum
  end

  test "kapasite dolunca onay veritabanı tarafından reddedilir" do
    grup = CalismaGrubu.find(7) # kapasite 3, 2 onaylı üye
    grup.uyelikler.create!(kullanici_id: 6, durum: "onaylandi")
    grup.uyelikler.create!(kullanici_id: 7, durum: "beklemede")
    giris_yap "mehmet.yilmaz@ogr.kampus.edu.tr" # grup 7'nin yöneticisi
    patch grup_uyelik_path(7, 7), params: { karar: "onaylandi" }
    assert_equal "Grup kapasitesi dolu (3 / 3)", flash[:alert]
    assert_equal "beklemede", GrupUyesi.find([7, 7]).durum
  end

  test "yönetici olmayan üye başvuru onaylayamaz" do
    giris_yap "zeynep.kaya@ogr.kampus.edu.tr" # grup 1'in sıradan üyesi
    patch grup_uyelik_path(1, 9), params: { karar: "onaylandi" }
    assert_equal "beklemede", GrupUyesi.find([1, 9]).durum
  end

  test "SQL injection denemesi arama sorgusunu bozmaz" do
    giris_yap "mehmet.yilmaz@ogr.kampus.edu.tr"
    get gruplar_path, params: { q: "x' OR '1'='1" }
    assert_response :success
    assert_select "h2", count: 0
  end

  test "grup açıklamasındaki script etiketi kaçışlanır (XSS)" do
    giris_yap "elif.sahin@ogr.kampus.edu.tr"
    post gruplar_path, params: { calisma_grubu: { ders_id: 1, ad: "XSS", kapasite: 4, aciklama: "<script>alert(1)</script>" } }
    follow_redirect!
    refute_includes response.body, "<script>alert(1)</script>"
    assert_includes response.body, "&lt;script&gt;alert(1)&lt;/script&gt;"
  end
end
