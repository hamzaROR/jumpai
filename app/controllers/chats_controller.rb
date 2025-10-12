# app/controllers/chats_controller.rb
class ChatsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_conversation

  # GET /chats
  def index
    # Ensure @messages is never nil
    @messages = @conversation.messages.order(:created_at) || []
  end

  # POST /chats
  def create
    user_text = params[:message].to_s.strip
    if user_text.blank?
      return render json: { error: "Empty message" }, status: :unprocessable_entity
    end

    # Save user's message
    @conversation.messages.create!(role: "user", content: user_text)

    # Build message array for Groq
    messages_for_ai = build_messages_for_llm(@conversation, user_text)

    # Call Groq API
    ai_reply = GroqService.new.chat(messages_for_ai)

    if ai_reply.include?("{") && ai_reply.include?("action")
      begin
        parsed = JSON.parse(ai_reply) rescue nil

        if parsed && parsed["action"] == "create_event"
          svc = GoogleCalendarService.new(current_user)
          event = svc.create_event(
            title: parsed["title"],
            description: parsed["description"],
            start_time: parsed["start_time"],
            end_time: parsed["end_time"],
            attendees: parsed["attendees"] || []
          )
          @conversation.messages.create!(role: "assistant", content: "📅 Scheduled event: #{event.summary}")
          return render json: { reply: "📅 Scheduled event: #{event.summary}" }

        elsif parsed && parsed["action"] == "create_hubspot_task"
          svc = HubspotService.new(current_user)
          task = svc.create_task(
            contact_email: parsed["contact_email"],
            title: parsed["title"],
            note: parsed["note"]
          )
          if task
            @conversation.messages.create!(role: "assistant", content: "✅ Created HubSpot task: #{task['id']}")
            return render json: { reply: "✅ Created HubSpot task for #{parsed['contact_email']}" }
          else
            @conversation.messages.create!(role: "assistant", content: "⚠️ Failed to create HubSpot task")
            return render json: { reply: "⚠️ Failed to create HubSpot task" }
          end
        end

      rescue => e
        Rails.logger.error("Tool call failed: #{e.message}")
      end
    end


    # Save AI response
    @conversation.messages.create!(role: "assistant", content: ai_reply)

    render json: { reply: ai_reply }
  rescue => e
    Rails.logger.error("ChatsController#create error: #{e.class} #{e.message}\n#{e.backtrace.join("\n")}")
    render json: { error: "Something went wrong" }, status: 500
  end

  private

  # Set or create main conversation for the user
  def set_conversation
    @conversation = current_user.conversations.first_or_create!(title: "Main Chat")
  end



  def build_messages_for_llm(conversation, latest_user_message)
    system_prompt = {
      role: "system",
      content: <<~PROMPT
        You are an AI assistant for financial advisors.
        You have access to Gmail, HubSpot, and Google Calendar data.

        ## How to respond:
        - If the user asks you to **schedule or create a meeting**, respond ONLY with a JSON object like this:
          {
            "action": "create_event",
            "title": "Meeting with Sara Smith",
            "description": "Discuss portfolio",
            "start_time": "2025-10-15T15:00:00Z",
            "end_time": "2025-10-15T15:30:00Z",
            "attendees": ["sara@example.com"]
          }

        - If the user asks you to **create a HubSpot task**, respond ONLY with a JSON object like this:
          {
            "action": "create_hubspot_task",
            "contact_email": "john@example.com",
            "title": "Follow up with John",
            "note": "Call John about the new pricing plan."
          }

        - If the user asks for anything else, reply in plain text.

        Do not include any explanations or extra text when returning JSON.
      PROMPT
    }


    # --- Fetch all Gmail emails ---
    emails = current_user.gmail_emails
              .order(received_at: :desc)
              .limit(10) # limit to most recent 10
              .map do |e|
                "Email: #{e.subject} - #{e.snippet} (From: #{e.sender}, Received at: #{e.received_at})"
              end

    # --- Fetch all HubSpot contacts ---
    contacts = current_user.hubspot_contacts
                .order(created_at: :desc)
                .limit(10)
                .map do |c|
                  props = c.properties || {}
                  "Contact: #{c.first_name} #{c.last_name} (#{c.email}) | Properties: #{props.to_json}"
                end

    # --- Fetch all Google Calendar events ---
    events = current_user.google_calendar_events
               .order(start_time: :desc)
               .limit(10)
               .map do |ev|
                 attendees = ev.attendees.present? ? JSON.parse(ev.attendees).join(", ") : "None"
                 "Event: #{ev.title} - #{ev.description} | Start: #{ev.start_time}, End: #{ev.end_time}, Attendees: #{attendees}"
               end

    # --- Combine context safely ---
    context_message = {
      role: "system",
      content: "Here is the user's recent context:\n" + ((emails + contacts + events).join("\n"))
    }

    # --- Include recent chat messages ---
    recent_messages = conversation.messages.order(:created_at).last(10).map do |m|
      { role: m.role, content: m.content }
    end
    recent_messages << { role: "user", content: latest_user_message }

    [system_prompt, context_message] + recent_messages
  end


  
end



  # def build_messages_for_llm(conversation, latest_user_message)
  #   system_prompt = {
  #     role: "system",
  #     content: "You are an AI assistant for financial advisors. Use emails, HubSpot contacts, and calendar events to answer questions accurately."
  #   }

  #   # --- Generate embedding for query ---
  #   query_embedding = EmbeddingService.new.generate(latest_user_message) || []
  #   return [system_prompt, { role: "system", content: "Unable to generate embedding." }] if query_embedding.empty?

  #   vector_literal = "ARRAY[#{query_embedding.join(',')}]::vector"

  #   # --- RAG: Top relevant Gmail emails ---
  #   top_emails = current_user.gmail_emails
  #                   .where.not(embedding: nil)
  #                   .order(Arel.sql("embedding <=> #{vector_literal}"))
  #                   .limit(5)
  #                   .pluck(:subject, :snippet)
  #                   .map { |s, sn| "Email: #{s} - #{sn}" } rescue []

  #   # --- RAG: Top relevant HubSpot contacts ---
  #   top_contacts = current_user.hubspot_contacts
  #                      .where.not(embedding: nil)
  #                      .order(Arel.sql("embedding <=> #{vector_literal}"))
  #                      .limit(5)
  #                      .pluck(:first_name, :last_name, :email)
  #                      .map { |fn, ln, em| "Contact: #{fn} #{ln} (#{em})" } rescue []

  #   # --- RAG: Top relevant Calendar events ---
  #   top_events = current_user.google_calendar_events
  #                     .where.not(embedding: nil)
  #                     .order(Arel.sql("embedding <=> #{vector_literal}"))
  #                     .limit(5)
  #                     .pluck(:title, :description)
  #                     .map { |t, d| "Event: #{t} - #{d}" } rescue []

  #   # Combine context safely
  #   context_message = {
  #     role: "system",
  #     content: "Here is the user's recent context:\n" + ((top_emails + top_contacts + top_events) || []).join("\n")
  #   }

  #   # --- Include recent chat messages ---
  #   recent_messages = conversation.messages.order(:created_at).last(10).map do |m|
  #     { role: m.role, content: m.content }
  #   end
  #   recent_messages << { role: "user", content: latest_user_message }

  #   [system_prompt, context_message] + recent_messages
  # end