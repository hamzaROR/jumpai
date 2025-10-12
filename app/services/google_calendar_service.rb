# app/services/google_calendar_service.rb
require 'google/apis/calendar_v3'

class GoogleCalendarService
  def initialize(user)
    @user = user
    @service = Google::Apis::CalendarV3::CalendarService.new
    @service.authorization = google_credentials
  end

  def create_event(title:, description:, start_time:, end_time:, attendees: [])
    event = Google::Apis::CalendarV3::Event.new(
      summary: title,
      description: description,
      start: Google::Apis::CalendarV3::EventDateTime.new(date_time: start_time),
      end: Google::Apis::CalendarV3::EventDateTime.new(date_time: end_time),
      attendees: attendees.map { |email| { email: email } }
    )
    @service.insert_event('primary', event)
  end

  private

  def google_credentials
    Google::Auth::UserRefreshCredentials.new(
      client_id: ENV["GOOGLE_CLIENT_ID"],
      client_secret: ENV["GOOGLE_CLIENT_SECRET"],
      access_token: @user.access_token,
      refresh_token: @user.refresh_token,
      scope: "https://www.googleapis.com/auth/calendar",
      additional_parameters: { "access_type" => "offline" }
    )
  end
end
