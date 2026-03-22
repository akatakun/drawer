class CreateCards < ActiveRecord::Migration[8.1]
  def change
    create_table :cards do |t|
      t.string   :question,    null: false
      t.string   :answer,      null: false
      t.integer  :state,       null: false, default: 0
      t.float    :stability,   null: false, default: 0.0
      t.float    :difficulty,  null: false, default: 0.0
      t.integer  :reps,        null: false, default: 0
      t.integer  :lapses,      null: false, default: 0
      t.datetime :due
      t.datetime :reviewed_at

      t.timestamps
    end
  end
end
