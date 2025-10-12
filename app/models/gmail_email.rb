# app/models/gmail_email.rb
class GmailEmail < ApplicationRecord
  belongs_to :user

  # before_save :generate_embedding, if: -> { embedding.nil? && snippet.present? }

  private

  def generate_embedding
    self.embedding = EmbeddingService.new.generate(snippet)
  end
end
