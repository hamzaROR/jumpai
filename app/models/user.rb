class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable,
         :omniauthable, omniauth_providers: [:google_oauth2]

  has_one :hubspot_account, dependent: :destroy
  has_many :conversations, dependent: :destroy
  has_many :gmail_emails, dependent: :destroy
  has_many :hubspot_contacts, dependent: :destroy
  has_many :google_calendar_events, dependent: :destroy

  def self.from_omniauth(auth)
    user = where(provider: auth.provider, uid: auth.uid).first_or_initialize
    user.email = auth.info.email if user.email.blank?
    user.access_token = auth.credentials.token
    user.refresh_token = auth.credentials.refresh_token if auth.credentials.refresh_token.present?
    user.token_expires_at = Time.at(auth.credentials.expires_at) if auth.credentials.expires_at
    user.password ||= Devise.friendly_token[0, 20]
    user.save!
    user
  end
end