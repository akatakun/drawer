class AddExternalIdToCards < ActiveRecord::Migration[8.1]
  def change
    add_column :cards, :external_id, :string
    add_index :cards, :external_id, unique: true
  end
end
