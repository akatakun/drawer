class Card < ApplicationRecord
  enum :state, { fresh: 0, learning: 1, review: 2, relearning: 3 }

  scope :reviewable, -> {
    where(due: nil).or(where(due: ..Time.current))
  }

  def elapsed_days
    reviewed_at ? (Time.current.to_date - reviewed_at.to_date).to_i : 0
  end

  def scheduled_days
    reviewed_at && due ? (due.to_date - reviewed_at.to_date).to_i : 0
  end

  def to_fsrs
    Fsrs::Card.from_h(
      state: self.class.states[state],
      stability: stability,
      difficulty: difficulty,
      reps: reps,
      lapses: lapses,
      due: due&.to_datetime || DateTime.new,
      last_review: reviewed_at&.to_datetime,
      elapsed_days: elapsed_days,
      scheduled_days: scheduled_days
    )
  end

  def apply_fsrs!(fsrs_card)
    update!(
      state: fsrs_card.state,
      stability: fsrs_card.stability,
      difficulty: fsrs_card.difficulty,
      reps: fsrs_card.reps,
      lapses: fsrs_card.lapses,
      due: fsrs_card.due,
      reviewed_at: fsrs_card.last_review
    )
  end
end
