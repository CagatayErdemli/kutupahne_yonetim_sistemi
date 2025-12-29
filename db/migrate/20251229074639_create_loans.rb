class CreateLoans < ActiveRecord::Migration[8.0]
  def change
    create_table :loans do |t|
      t.date :due_date, null: false
      t.date :return_date
      t.integer :status, default: 0, null: false
      t.references :user, null: false, foreign_key: true
      t.references :book, null: false, foreign_key: true

      t.timestamps
    end
    add_index :loans, :status
    add_index :loans, :due_date

  end
end
