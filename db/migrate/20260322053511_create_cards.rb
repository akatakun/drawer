class CreateCards < ActiveRecord::Migration[8.1]
  def change
    create_table :cards do |t|
      t.references :reference, foreign_key: true, null: true
      t.string   :question,   null: false
      t.string   :answer,     null: false
      t.integer  :state,      null: false, default: 0
      t.float    :stability,  null: false, default: 0.0
      t.float    :difficulty, null: false, default: 0.0
      t.integer  :reps,       null: false, default: 0
      t.integer  :lapses,     null: false, default: 0
      t.datetime :due
      t.datetime :last_review

      t.timestamps
    end
  end
end
