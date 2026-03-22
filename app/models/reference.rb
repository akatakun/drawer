class Reference < ApplicationRecord
  has_many :cards, dependent: :nullify

  validates :source, presence: true
  validates :identifier, presence: true, uniqueness: { scope: :source }
end
