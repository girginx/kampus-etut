Rails.application.config.filter_parameters += [
  :passw, :sifre, :email, :secret, :token, :_key, :crypt, :salt, :certificate, :otp, :ssn, :cvv, :cvc
]
