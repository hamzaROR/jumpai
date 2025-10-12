class EmbeddingService
  def initialize(api_key = ENV["GROQ_API_KEY"])
    @api_key = api_key
  end

  # def generate(text)
  #   uri = URI("https://api.groq.com/openai/v1/embeddings")
  #   req = Net::HTTP::Post.new(uri)
  #   req["Authorization"] = "Bearer #{@api_key}"
  #   req["Content-Type"] = "application/json"
  #   req.body = {
  #     model: "openai/text-embedding-3-small",
  #     input: text
  #   }.to_json

  #   res = Net::HTTP.start(uri.hostname, uri.port, use_ssl: true) { |http| http.request(req) }
  #   body = JSON.parse(res.body)
  #   body.dig("data", 0, "embedding")
  # end

  def generate(text)
    uri = URI("https://api.groq.com/openai/v1/embeddings")
    req = Net::HTTP::Post.new(uri)
    req["Authorization"] = "Bearer #{@api_key}"
    req["Content-Type"] = "application/json"
    req.body = { model: "openai/text-embedding-3-small", input: text }.to_json

    res = Net::HTTP.start(uri.hostname, uri.port, use_ssl: true) { |http| http.request(req) }
    Rails.logger.info("EmbeddingService response: #{res.body}")
    body = JSON.parse(res.body)
    body.dig("data", 0, "embedding")
  rescue => e
    Rails.logger.error("EmbeddingService error: #{e.message}")
    nil
  end
  
end
