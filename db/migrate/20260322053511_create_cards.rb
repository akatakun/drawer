class CreateCards < ActiveRecord::Migration[8.1]
  def change
    create_table :cards do |t|
      t.string  :question, null: false
      t.string  :answer,   null: false
      t.integer :reps,     null: false, default: 0
      t.integer :lapses,   null: false, default: 0

      t.timestamps
    end
  end
end
