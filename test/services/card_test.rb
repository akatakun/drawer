require "test_helper"
require "services/card"

class ServicesCardTest < ActiveSupport::TestCase
  # 非ユニークな Reference 属性（例: source のみ）で絞っても、
  # 該当 Reference すべてに紐付く Card が返ることを保証する
  # （以前は Reference.find_by で最初の 1 件しか拾えず、他 Reference の Card が取りこぼされていた）
  test "filter by non-unique reference attribute returns all matching cards" do
    ref_a = Reference.create!(source: "obsidian", identifier: "notes/a.md", title: "A")
    ref_b = Reference.create!(source: "obsidian", identifier: "notes/b.md", title: "B")
    ref_other = Reference.create!(source: "wikipedia", identifier: "https://example.com/x", title: "X")

    card_a = Card.create!(question: "qa", answer: "aa", reference: ref_a)
    card_b = Card.create!(question: "qb", answer: "ab", reference: ref_b)
    Card.create!(question: "qx", answer: "ax", reference: ref_other)

    result = Services::Card.filter(source: "obsidian")

    assert_equal [card_a.id, card_b.id].sort, result.pluck(:id).sort
  end

  test "filter by reference composite key returns only matching cards" do
    ref_a = Reference.create!(source: "obsidian", identifier: "notes/a.md", title: "A")
    ref_b = Reference.create!(source: "obsidian", identifier: "notes/b.md", title: "B")

    card_a = Card.create!(question: "qa", answer: "aa", reference: ref_a)
    Card.create!(question: "qb", answer: "ab", reference: ref_b)

    result = Services::Card.filter(source: "obsidian", identifier: "notes/a.md")

    assert_equal [card_a.id], result.pluck(:id)
  end

  test "filter by non-existent reference returns empty" do
    result = Services::Card.filter(source: "nonexistent_source")
    assert_equal [], result.pluck(:id)
  end

  test "pick_for_review returns a reviewable card when one is due" do
    ref = Reference.create!(source: "srs", identifier: "notes/srs.md")
    due_card = Card.create!(question: "due", answer: "a", reference: ref, due: 1.hour.ago)
    Card.create!(question: "future", answer: "a", reference: ref, due: 1.day.from_now)

    scope = Services::Card.filter(source: "srs")

    assert_equal due_card.id, Services::Card.pick_for_review(scope).id
  end

  # 復習期限のカードがない場合、due 最小の1枚に固定されると
  # 前倒しレビューでは間隔がほぼ伸びず同じカードが出続けるため、
  # 全カードからランダムに選ぶ
  test "pick_for_review picks randomly from all cards when none are reviewable" do
    ref = Reference.create!(source: "srs", identifier: "notes/srs.md")
    cards = 6.times.map do |i|
      Card.create!(question: "q#{i}", answer: "a#{i}", reference: ref, due: (i + 1).days.from_now)
    end

    scope = Services::Card.filter(source: "srs")
    picked = Array.new(100) { Services::Card.pick_for_review(scope).id }.uniq

    assert_includes picked, cards.last.id
    assert_operator picked.size, :>, 1
  end

  test "pick_for_review returns nil when scope is empty" do
    scope = Services::Card.filter(source: "nonexistent_source")

    assert_nil Services::Card.pick_for_review(scope)
  end

  test "filter_one! raises when multiple cards match non-unique reference attribute" do
    ref_a = Reference.create!(source: "obsidian", identifier: "notes/a.md", title: "A")
    ref_b = Reference.create!(source: "obsidian", identifier: "notes/b.md", title: "B")
    Card.create!(question: "qa", answer: "aa", reference: ref_a)
    Card.create!(question: "qb", answer: "ab", reference: ref_b)

    assert_raises(RuntimeError) do
      Services::Card.filter_one!(source: "obsidian")
    end
  end
end
