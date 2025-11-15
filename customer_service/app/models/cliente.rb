class Cliente < ApplicationRecord
  validates :nombre_razon_social, presence: true
  validates :identificacion, presence: true, uniqueness: true
  validates :correo, format: { with: URI::MailTo::EMAIL_REGEXP }, allow_blank: true
end
