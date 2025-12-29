class CreateBooks < ActiveRecord::Migration[8.0]
  def change
    create_table :books do |t|
      t.string :title, null: false
      t.text :description
      t.integer :publication_year
      t.integer :stock_count, default: 3, null: false
      t.integer :status, default: 0, null: false
      t.decimal :rating, precision: 3, scale: 2, default: 0.0
      t.references :category, null: false, foreign_key: true
      t.references :author, null: false, foreign_key: true



      t.timestamps
    end
    add_index :books, :title
    add_index :books, :status
  end
end
