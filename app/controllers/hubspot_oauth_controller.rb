# app/controllers/hubspot_oauth_controller.rb
class HubspotOauthController < ApplicationController
  before_action :authenticate_user!

  require 'net/http'
  require 'uri'
  require 'json'
  require 'cgi'

  def connect
    client_id = ENV.fetch("HUBSPOT_CLIENT_ID")
    redirect_uri = "#{request.base_url}/hubspot/callback"
    scopes = "crm.objects.contacts.read crm.objects.contacts.write oauth"
    # auth_url = "https://app.hubspot.com/oauth/authorize?client_id=#{CGI.escape(client_id)}&redirect_uri=#{CGI.escape(redirect_uri)}&scope=#{CGI.escape(scopes)}&response_type=code"
    auth_url = "https://app-na2.hubspot.com/oauth/authorize?client_id=#{CGI.escape(client_id)}&redirect_uri=#{CGI.escape(redirect_uri)}&scope=#{CGI.escape(scopes)}&response_type=code"
    redirect_to auth_url, allow_other_host: true
  end

  def callback
    code = params[:code]
    if code.blank?
      render plain: "HubSpot callback missing code param", status: :bad_request and return
    end

    uri = URI("https://api.hubapi.com/oauth/v1/token")
    res = Net::HTTP.post_form(uri, {
      grant_type: "authorization_code",
      client_id: ENV.fetch("HUBSPOT_CLIENT_ID"),
      client_secret: ENV.fetch("HUBSPOT_CLIENT_SECRET"),
      redirect_uri: "#{request.base_url}/hubspot/callback",
      code: code
    })

    unless res.is_a?(Net::HTTPSuccess)
      render plain: "Token exchange failed: #{res.code} #{res.body}", status: :bad_request and return
    end

    body = JSON.parse(res.body)

    account = current_user.hubspot_account || current_user.build_hubspot_account
    account.update!(
      portal_id: body["hub_id"].to_s,
      access_token: body["access_token"],
      refresh_token: body["refresh_token"],
      expires_at: Time.current + body["expires_in"].to_i.seconds,
      scope: body["scope"].to_s
    )

    redirect_to root_path, notice: "HubSpot connected"
  end
end
