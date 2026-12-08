class AddPortfolioDetails < ActiveRecord::Migration[8.1]
  def change
    change_table :projects, bulk: true do |t|
      t.string :role
      t.string :client_kind
      t.date :started_on
      t.date :ended_on
      t.integer :position, default: 0, null: false
    end
    add_index :projects, :position

    change_table :profiles, bulk: true do |t|
      t.string :intro
      t.string :location
      t.string :email
    end
  end
end
