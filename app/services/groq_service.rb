class GroqService
  # Use a supported model
  GROQ_MODEL = "openai/gpt-oss-20b"

  def initialize
    @api_key = ENV["GROQ_API_KEY"]
  end

  def chat(messages)
    uri = URI("https://api.groq.com/openai/v1/chat/completions")
    req = Net::HTTP::Post.new(uri)
    req["Authorization"] = "Bearer #{@api_key}"
    req["Content-Type"] = "application/json"
    req.body = {
      model: GROQ_MODEL,
      messages: messages,
      temperature: 0.7,
      max_completion_tokens: 300
    }.to_json

    res = Net::HTTP.start(uri.hostname, uri.port, use_ssl: true) { |http| http.request(req) }

    if res.is_a?(Net::HTTPSuccess)
      body = JSON.parse(res.body)
      return body.dig("choices", 0, "message", "content")&.strip || "Hmm... no response."
    else
      Rails.logger.error("Groq API error: #{res.code} #{res.body}")
      return "Sorry — I couldn't reach the Groq service."
    end
  rescue => e
    Rails.logger.error("GroqService error: #{e.class} #{e.message}")
    "Sorry — I couldn't reach the Groq service."
  end
end
