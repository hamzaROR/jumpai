# app/controllers/tools_controller.rb
class ToolsController < ApplicationController
  before_action :authenticate_user!

  # POST /tools/google_calendar_event
  def create_google_event
    svc = GoogleCalendarService.new(current_user)
    event = svc.create_event(
      title: params[:title],
      description: params[:description],
      start_time: params[:start_time],
      end_time: params[:end_time],
      attendees: params[:attendees] || []
    )

    if event
      render json: { success: true, event_id: event.id }
    else
      render json: { success: false }, status: 422
    end
  end

  # POST /tools/hubspot_task
  def create_hubspot_task
    svc = HubspotService.new(current_user)
    task = svc.create_task(
      contact_email: params[:contact_email],
      title: params[:title],
      note: params[:note]
    )

    if task
      render json: { success: true, task_id: task["id"] }
    else
      render json: { success: false }, status: 422
    end
  end
end
