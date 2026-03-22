require "test_helper"

class ReferenceTest < ActiveSupport::TestCase
  test "source and identifier are required" do
    ref = Reference.new
    assert_not ref.valid?
    assert_includes ref.errors[:source],     "can't be blank"
    assert_includes ref.errors[:identifier], "can't be blank"
  end

  test "source + identifier must be unique" do
    existing = references(:wikipedia_tokyo)
    dup = Reference.new(source: existing.source, identifier: existing.identifier)
    assert_not dup.valid?
    assert_includes dup.errors[:identifier], "has already been taken"
  end

  test "has many cards" do
    ref = references(:wikipedia_tokyo)
    assert_respond_to ref, :cards
  end

  test "nullifies cards on destroy" do
    ref = references(:wikipedia_tokyo)
    card = Card.create!(question: "Q", answer: "A", reference: ref)
    ref.destroy!
    card.reload
    assert_nil card.reference_id
  end
end
