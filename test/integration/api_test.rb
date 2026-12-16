require "test_helper"

class ApiTest < ActionDispatch::IntegrationTest
  test "GET /api/groups 200 ve JSON liste döner" do
    get "/api/groups"
    assert_response :ok
    json = JSON.parse(response.body)
    assert_equal 7, json.size
    assert_equal "SQL Ustaları", json.first["ad"]
  end

  test "GET /api/groups?ders=BIL301 filtreler" do
    get "/api/groups", params: { ders: "bil301" }
    assert_equal [1, 2], JSON.parse(response.body).map { |g| g["id"] }
  end

  test "GET /api/groups/:id bulunamazsa 404" do
    get "/api/groups/9999"
    assert_response :not_found
  end

  test "POST /api/groups kimliksiz 401" do
    post "/api/groups", params: { group: { ders_id: 1, ad: "API", kapasite: 4 } }, as: :json
    assert_response :unauthorized
  end

  test "POST /api/groups kimlikle 201, hatalı veriyle 422" do
    post "/api/groups", params: { group: { ders_id: 1, ad: "API Grubu", kapasite: 4 } }, as: :json,
                        headers: basic_auth("elif.sahin@ogr.kampus.edu.tr")
    assert_response :created
    assert_equal "API Grubu", JSON.parse(response.body)["ad"]

    post "/api/groups", params: { group: { ders_id: 1, ad: "Kötü", kapasite: 99 } }, as: :json,
                        headers: basic_auth("elif.sahin@ogr.kampus.edu.tr")
    assert_response :unprocessable_entity
  end

  test "PATCH /api/groups/:id yönetici değilse 403, yöneticiyse 200" do
    patch "/api/groups/1", params: { group: { kapasite: 6 } }, as: :json, headers: basic_auth("zeynep.kaya@ogr.kampus.edu.tr")
    assert_response :forbidden
    patch "/api/groups/1", params: { group: { kapasite: 6 } }, as: :json, headers: basic_auth("mehmet.yilmaz@ogr.kampus.edu.tr")
    assert_response :ok
    assert_equal 6, CalismaGrubu.find(1).kapasite
  end

  test "DELETE /api/groups/:id yöneticiyle 204" do
    delete "/api/groups/7", headers: basic_auth("mehmet.yilmaz@ogr.kampus.edu.tr")
    assert_response :no_content
    refute CalismaGrubu.exists?(7)
  end

  test "GET /api/sessions ve /api/sessions/:id" do
    get "/api/sessions", params: { group_id: 1 }
    assert_response :ok
    assert_equal 2, JSON.parse(response.body).size
    get "/api/sessions/1"
    assert_equal 4, JSON.parse(response.body)["katilimci_sayisi"]
  end
end
