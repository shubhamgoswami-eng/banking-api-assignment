class CreateUsers < ActiveRecord::Migration[8.1]
  def change
    create_table :users do |t|
      t.string  :name,       null: false
      t.string  :email,      null: false
      t.string  :pin_digest, null: false
      t.decimal :balance,    null: false, precision: 15, scale: 2, default: "0.00"

      t.timestamps
    end

    add_index :users, :email, unique: true
  end
end
