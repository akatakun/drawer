json.extract! card, :id, :question, :answer, :reps, :lapses, :created_at, :updated_at
json.url card_url(card, format: :json)
