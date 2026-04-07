class Card < ApplicationRecord
  belongs_to :reference, optional: true

  enum :state, { fresh: 0, learning: 1, review: 2, relearning: 3 }

  validates :external_id, uniqueness: true, allow_nil: true

  scope :reviewable, -> {
    where(due: nil).or(where(due: ..Time.current))
  }

  def as_json(_options = nil)
    {
      id: id,
      external_id: external_id,
      question: question,
      answer: answer,
      state: state,
      reps: reps,
      lapses: lapses,
      due: due&.iso8601,
      last_review: last_review&.iso8601
    }
  end

  def elapsed_days
    last_review ? (Time.current.to_date - last_review.to_date).to_i : 0
  end

  def scheduled_days
    last_review && due ? (due.to_date - last_review.to_date).to_i : 0
  end
end
