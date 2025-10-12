# app/services/hubspot_service.rb
class HubspotService
  BASE_URL = "https://api.hubapi.com"

  def initialize(user)
    @user = user
    @access_token = user.hubspot_account.access_token
  end

  def create_task(contact_email:, title:, note:)
    refresh_token_if_needed

    contact_id = get_contact_id(contact_email)
    return Rails.logger.error("❌ No contact found for #{contact_email}") unless contact_id

    # Step 1: Create the task (no associations)
    uri = URI("#{BASE_URL}/crm/v3/objects/tasks")
    req = Net::HTTP::Post.new(uri)
    req["Authorization"] = "Bearer #{@access_token}"
    req["Content-Type"] = "application/json"
    req.body = {
      properties: {
        hs_task_subject: title,
        hs_task_body: note,
        hs_timestamp: (Time.now.to_f * 1000).to_i
      }
    }.to_json

    res = Net::HTTP.start(uri.hostname, uri.port, use_ssl: true) { |http| http.request(req) }

    unless res.is_a?(Net::HTTPSuccess)
      Rails.logger.error("❌ HubSpot error: #{res.code} #{res.message} - #{res.body}")
      return nil
    end

    task = JSON.parse(res.body)
    task_id = task["id"]

    # Step 2: Associate it inline (still within this method)
    assoc_uri = URI("#{BASE_URL}/crm/v4/objects/tasks/#{task_id}/associations/contacts/#{contact_id}/task_to_contact")
    assoc_req = Net::HTTP::Put.new(assoc_uri)
    assoc_req["Authorization"] = "Bearer #{@access_token}"
    assoc_req["Content-Type"] = "application/json"
    assoc_req.body = [].to_json

    assoc_res = Net::HTTP.start(assoc_uri.hostname, assoc_uri.port, use_ssl: true) { |http| http.request(assoc_req) }

    if assoc_res.is_a?(Net::HTTPSuccess)
      Rails.logger.info("✅ Created HubSpot task #{task_id} and associated with contact #{contact_id}")
      task
    else
      Rails.logger.error("⚠️ Created task #{task_id} but failed to associate: #{assoc_res.code} #{assoc_res.body}")
      task
    end
  rescue => e
    Rails.logger.error("HubSpot create task error: #{e.message}")
    nil
  end


  private

  def refresh_token_if_needed
    # Use your existing refresh_hubspot_token! logic here
  end

  def get_contact_id(email)
    uri = URI("#{BASE_URL}/crm/v3/objects/contacts/search")
    req = Net::HTTP::Post.new(uri)
    req["Authorization"] = "Bearer #{@access_token}"
    req["Content-Type"] = "application/json"

    req.body = {
      filterGroups: [
        {
          filters: [
            { propertyName: "email", operator: "EQ", value: email }
          ]
        }
      ],
      properties: ["email"]
    }.to_json

    res = Net::HTTP.start(uri.hostname, uri.port, use_ssl: true) { |http| http.request(req) }

    if res.is_a?(Net::HTTPSuccess)
      data = JSON.parse(res.body)
      if data["results"].present?
        return data["results"].first["id"]
      else
        Rails.logger.error("❌ No HubSpot contact found for #{email} — response: #{res.body}")
        return nil
      end
    else
      Rails.logger.error("❌ HubSpot search failed: #{res.code} #{res.message} - #{res.body}")
      nil
    end
  rescue => e
    Rails.logger.error("❌ HubSpot get_contact_id error: #{e.message}")
    nil
  end

end