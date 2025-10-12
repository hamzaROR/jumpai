# app/controllers/data_fetcher_controller.rb
class DataFetcherController < ApplicationController
  before_action :authenticate_user!

  require 'google/apis/gmail_v1'
  require 'google/apis/calendar_v3'
  require 'googleauth'
  require 'net/http'
  require 'json'

  def fetch
    fetch_gmail_messages
    fetch_google_calendar_events
    fetch_hubspot_contacts
    redirect_to root_path, notice: "Gmail, Calendar & HubSpot data fetched ✅"
  end

  private

  ### Google Calendar ###
  def fetch_google_calendar_events
    return unless current_user.access_token.present?

    service = Google::Apis::CalendarV3::CalendarService.new
    service.authorization = google_credentials

    now = Time.now.iso8601
    events = service.list_events(
      'primary',
      max_results: 50,
      single_events: true,
      order_by: 'startTime',
      time_min: now
    )

    events.items.each do |event|
      current_user.google_calendar_events.find_or_create_by(google_event_id: event.id) do |e|
        e.title = event.summary
        e.description = event.description
        e.start_time = event.start&.date_time || event.start&.date
        e.end_time = event.end&.date_time || event.end&.date
        e.attendees = event.attendees&.map { |a| a.email }&.to_json
      end
    end
  rescue => e
    Rails.logger.error("Google Calendar fetch error: #{e.class} #{e.message}")
  end  

  ### Gmail ###
  def fetch_gmail_messages
    return unless current_user.access_token.present?

    service = Google::Apis::GmailV1::GmailService.new
    service.authorization = google_credentials

    result = service.list_user_messages('me', max_results: 50)
    result.messages&.each do |msg_ref|
      msg = service.get_user_message('me', msg_ref.id, format: 'metadata')
      current_user.gmail_emails.find_or_create_by(gmail_message_id: msg.id) do |email|
        email.thread_id = msg.thread_id
        email.sender = msg.payload.headers.find { |h| h.name == "From" }&.value
        email.subject = msg.payload.headers.find { |h| h.name == "Subject" }&.value
        email.snippet = msg.snippet
        email.body = "" # metadata format does not include body
        email.received_at = msg.internal_date ? Time.at(msg.internal_date.to_i / 1000) : nil
      end
    end
  rescue => e
    Rails.logger.error("Gmail fetch error: #{e.class} #{e.message}")
  end

  def google_credentials
    Google::Auth::UserRefreshCredentials.new(
      client_id: ENV["GOOGLE_CLIENT_ID"],
      client_secret: ENV["GOOGLE_CLIENT_SECRET"],
      access_token: current_user.access_token,
      refresh_token: current_user.refresh_token,
      scope: [
        'email',
        'profile',
        'https://www.googleapis.com/auth/gmail.metadata',
        'https://www.googleapis.com/auth/calendar.readonly'
      ]
    )
  end

  ### HubSpot ###
  def fetch_hubspot_contacts
    return unless current_user.hubspot_account&.access_token.present?

    refresh_hubspot_token_if_needed

    uri = URI("https://api.hubapi.com/crm/v3/objects/contacts?limit=50")
    req = Net::HTTP::Get.new(uri)
    req["Authorization"] = "Bearer #{current_user.hubspot_account.access_token}"

    res = Net::HTTP.start(uri.hostname, uri.port, use_ssl: true) { |http| http.request(req) }

    # Retry once if unauthorized
    if res.code.to_i == 401
      refresh_hubspot_token!
      req["Authorization"] = "Bearer #{current_user.hubspot_account.access_token}"
      res = Net::HTTP.start(uri.hostname, uri.port, use_ssl: true) { |http| http.request(req) }
    end

    return unless res.is_a?(Net::HTTPSuccess)

    JSON.parse(res.body)["results"].each do |contact|
      current_user.hubspot_contacts.find_or_create_by(hubspot_id: contact["id"]) do |c|
        c.email = contact["properties"]["email"]
        c.first_name = contact["properties"]["firstname"]
        c.last_name = contact["properties"]["lastname"]
        c.properties = contact["properties"]
      end
    end
  rescue => e
    Rails.logger.error("HubSpot fetch error: #{e.class} #{e.message}")
  end

  def refresh_hubspot_token_if_needed
    account = current_user.hubspot_account
    return if account.expires_at&.> Time.current + 1.minute
    refresh_hubspot_token!
  end

  def refresh_hubspot_token!
    account = current_user.hubspot_account
    return unless account&.refresh_token.present?

    uri = URI("https://api.hubapi.com/oauth/v1/token")
    res = Net::HTTP.post_form(uri, {
      grant_type: "refresh_token",
      client_id: ENV.fetch("HUBSPOT_CLIENT_ID"),
      client_secret: ENV.fetch("HUBSPOT_CLIENT_SECRET"),
      refresh_token: account.refresh_token
    })

    unless res.is_a?(Net::HTTPSuccess)
      Rails.logger.error("HubSpot token refresh failed: #{res.code} #{res.body}")
      return
    end

    body = JSON.parse(res.body)
    account.update!(
      access_token: body["access_token"],
      expires_at: Time.current + body["expires_in"].to_i.seconds,
      refresh_token: body["refresh_token"] || account.refresh_token
    )
  end
end
