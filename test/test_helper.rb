ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"

# Test veritabanına örnek veriyi bir kez yükle; her test kendi transaction'ında çalışıp geri alınır.
unless Bolum.exists?
  ActiveRecord::Base.connection.execute(File.read(Rails.root.join("db/sql/02_seed.sql")))
  ActiveRecord::Base.connection.execute("SET TIME ZONE 'UTC'")
end

class ActionDispatch::IntegrationTest
  SIFRE = "Demo1234!".freeze

  def giris_yap(email)
    post giris_path, params: { email: email, sifre: SIFRE }
    assert_redirected_to root_path
  end

  def basic_auth(email, sifre = SIFRE)
    { "HTTP_AUTHORIZATION" => ActionController::HttpAuthentication::Basic.encode_credentials(email, sifre) }
  end
end
