class Card < ApplicationRecord
  enum :state, { new: 0, learning: 1, review: 2, relearning: 3 }
end
