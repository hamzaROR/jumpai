class GoogleCalendarEvent < ApplicationRecord
  belongs_to :user

  # before_save :generate_embedding, if: -> { embedding.nil? }

  private

  def generate_embedding
    text = "#{title} #{description}"
    embedding_result = EmbeddingService.new.generate(text)

    # fallback for demo if nil
    self.embedding = embedding_result.presence || Array.new(1024, 0.0)
  rescue => e
    Rails.logger.error("Failed to generate embedding for event #{id}: #{e.message}")
    self.embedding = Array.new(1024, 0.0)
  end
end
