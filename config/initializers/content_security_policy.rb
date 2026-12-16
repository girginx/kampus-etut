# İçerik Güvenlik Politikası (XSS'e karşı ek katman): yalnızca kendi sunucumuzdan ve
# Bootstrap'ın yüklendiği CDN'den script/stil çalıştırılabilir; satır içi script çalışmaz.
Rails.application.configure do
  config.content_security_policy do |policy|
    policy.default_src :self
    policy.script_src  :self, "https://cdn.jsdelivr.net"
    policy.style_src   :self, "https://cdn.jsdelivr.net", "https://fonts.googleapis.com", :unsafe_inline
    policy.img_src     :self, :data
    policy.font_src    :self, "https://cdn.jsdelivr.net", "https://fonts.gstatic.com"
    policy.object_src  :none
    policy.frame_ancestors :none
    policy.base_uri    :self
    policy.form_action :self
  end
end
