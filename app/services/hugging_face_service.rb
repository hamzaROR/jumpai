require "net/http"
require "json"

class HuggingFaceService
  # HF_API_URL = "https://api-inference.huggingface.co/models/google/gemma-2b-it"
  # HF_API_URL = "https://api-inference.huggingface.co/models/mistralai/Mistral-7B-Instruct-v0.2"
  HF_API_URL = "https://api-inference.huggingface.co/models/gpt2"


  def initialize
    @api_key = ENV["HUGGINGFACE_API_KEY"]
  end

  def chat(messages)
    prompt = build_prompt(messages)

    uri = URI(HF_API_URL)
    req = Net::HTTP::Post.new(uri)
    req["Authorization"] = "Bearer #{@api_key}"
    req["Content-Type"] = "application/json"
    req.body = {
      inputs: prompt,
      parameters: { max_new_tokens: 250, temperature: 0.7 }
    }.to_json

    Rails.logger.info("🚀 Sending request to Hugging Face: #{uri}")
    Rails.logger.info("🧠 Prompt: #{prompt}")

    res = Net::HTTP.start(uri.hostname, uri.port, use_ssl: true) do |http|
      http.request(req)
    end

    Rails.logger.info("📬 Response code: #{res.code}")
    Rails.logger.info("📦 Response body: #{res.body}")

    if res.is_a?(Net::HTTPSuccess)
      body = JSON.parse(res.body)
      if body.is_a?(Array) && body.first["generated_text"]
        return clean_response(body.first["generated_text"])
      elsif body.dig("generated_text")
        return clean_response(body["generated_text"])
      else
        return "Hmm... I couldn’t understand that."
      end
    else
      Rails.logger.error("❌ HuggingFace API error: #{res.code} #{res.body}")
      return "Sorry — I couldn't reach the Hugging Face service."
    end
  rescue => e
    Rails.logger.error("💥 HuggingFaceService error: #{e.class} #{e.message}\n#{e.backtrace.join("\n")}")
    "Sorry — I couldn't reach the Hugging Face service."
  end

  private

  def build_prompt(messages)
    messages.map do |m|
      prefix = case m[:role]
               when "assistant" then "AI:"
               when "system" then "System:"
               else "User:"
               end
      "#{prefix} #{m[:content]}"
    end.join("\n") + "\nAI:"
  end

  def clean_response(text)
    text.gsub(/^.*AI:\s*/m, "").strip
  end
end
