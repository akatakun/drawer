require "fsrs"

module Services
  module Card
    module_function

    # @param filter [Hash<Symbol, Object>] 検索条件
    # @return [ActiveRecord::Relation]
    def filter(filter)
      return ::Card.all if filter.empty?

      ref_only = Reference.column_names - ::Card.column_names
      ref_filter, card_filter = filter.partition { |k, _| ref_only.include?(k.to_s) }.map(&:to_h)

      scope = ::Card.all
      scope = scope.where(card_filter) if card_filter.any?

      if ref_filter.any?
        scope = scope.where(reference: Reference.where(ref_filter))
      end

      scope
    end

    # @param filter [Hash] 検索条件
    # @return [::Card]
    # @raise [RuntimeError] 0件または複数件の場合
    def filter_one!(filter)
      cards = filter(filter)
      count = cards.count
      raise "Card not found" if count == 0
      raise "Multiple cards found (#{count}). Use a more specific filter." if count > 1
      cards.take
    end

    # 復習期限のカードからランダムに1枚選ぶ。
    # 期限のカードがなければ全カードからランダムに1枚を前倒しで選ぶ
    # （due 最小1枚に固定すると、前倒しレビューでは間隔がほぼ伸びず
    # 同じカードが出続けるため）。
    # SQL の RANDOM() はクエリキャッシュ下で毎回同じ結果を返すため、
    # Ruby 側の乱数で選ぶ
    # @param scope [ActiveRecord::Relation]
    # @return [::Card, nil]
    def pick_for_review(scope)
      id = scope.reviewable.pluck(:id).sample || scope.pluck(:id).sample
      ::Card.find(id) if id
    end

    # @param card [::Card]
    # @return [Fsrs::Card]
    def convert_to_fsrs(card)
      Fsrs::Card.from_h(
        state: ::Card.states[card.state],
        stability: card.stability,
        difficulty: card.difficulty,
        reps: card.reps,
        lapses: card.lapses,
        due: card.due&.to_datetime || DateTime.new,
        last_review: card.last_review&.to_datetime,
        elapsed_days: card.elapsed_days,
        scheduled_days: card.scheduled_days
      )
    end

    # @param card [::Card]
    # @param fsrs_card [Fsrs::Card]
    # @return [::Card]
    def apply_fsrs!(card, fsrs_card)
      card.update!(
        state: fsrs_card.state,
        stability: fsrs_card.stability,
        difficulty: fsrs_card.difficulty,
        reps: fsrs_card.reps,
        lapses: fsrs_card.lapses,
        due: fsrs_card.due,
        last_review: fsrs_card.last_review
      )
    end

    # @param card [::Card]
    # @param rating [Integer] Fsrs::Rating の定数 (AGAIN, HARD, GOOD, EASY)
    # @return [::Card]
    def review!(card, rating)
      scheduler = Fsrs::Scheduler.new
      result = scheduler.repeat(convert_to_fsrs(card), Time.now.utc.to_datetime)
      apply_fsrs!(card, result[rating].card)
    end

    # @param card [::Card]
    # @return [::Card]
    def remembered!(card)
      review!(card, Fsrs::Rating::GOOD)
    end

    # @param card [::Card]
    # @return [::Card]
    def forgot!(card)
      review!(card, Fsrs::Rating::AGAIN)
    end

  end
end
