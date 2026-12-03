class RemodelAlaila < ActiveRecord::Migration[8.1]
  def change
    add_column :products, :store, :string, null: false, default: "demo"
    add_index :products, :store
    add_column :barcodes, :price, :decimal, precision: 10, scale: 2
    add_column :barcodes, :label, :string
    add_column :barcodes, :units, :integer, null: false, default: 1

    create_table :admin_users do |t|
      t.string :username, null: false
      t.string :display_name
      t.string :password_digest, null: false
      t.string :role, null: false, default: "regular"
      t.boolean :active, null: false, default: true
      t.timestamps
    end
    add_index :admin_users, :username, unique: true

    create_table :sales do |t|
      t.references :admin_user, foreign_key: true
      t.string :store, null: false, default: "alaila"
      t.decimal :total, precision: 12, scale: 2, null: false, default: 0
      t.decimal :paid, precision: 12, scale: 2
      t.timestamps
    end
    create_table :sale_items do |t|
      t.references :sale, null: false, foreign_key: true
      t.references :product, foreign_key: true
      t.references :barcode, foreign_key: { on_delete: :nullify }
      t.string :name, null: false
      t.string :label
      t.string :code
      t.integer :qty, null: false, default: 1
      t.integer :units, null: false, default: 1
      t.decimal :unit_price, precision: 10, scale: 2, null: false, default: 0
      t.timestamps
    end
  end
end
