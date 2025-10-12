# app/models/hubspot_contact.rb
class HubspotContact < ApplicationRecord
  belongs_to :user

  # before_save :generate_embedding, if: -> { embedding.nil? && email.present? }

  private

  # Simple custom embedding method
  def generate_embedding
    text = "#{first_name} #{last_name} #{email} #{properties.to_json}"
    self.embedding = simple_embedding(text)
  end

  # Naive embedding function (demo purposes)
  def simple_embedding(text, size: 1024)
    text = text.downcase
    vector = Array.new(size, 0)

    text.each_char.with_index do |char, i|
      vector[i % size] += char.ord
    end

    # normalize
    sum = Math.sqrt(vector.map { |x| x**2 }.sum)
    vector.map { |x| x / sum.to_f }
  end


end
