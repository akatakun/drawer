class CreateReferences < ActiveRecord::Migration[8.1]
  def change
    create_table :references do |t|
      t.string :source,     null: false
      t.string :identifier, null: false
      t.string :title

      t.timestamps
    end

    add_index :references, [ :source, :identifier ], unique: true
  end
end
