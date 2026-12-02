class CreateProductsAndBarcodes < ActiveRecord::Migration[8.1]
  def change
    create_table :products do |t|
      t.string :name, null: false
      t.string :category, null: false, default: "عام"
      t.decimal :price, precision: 10, scale: 2, null: false, default: 0
      t.integer :stock, null: false, default: 0
      t.timestamps
    end
    create_table :barcodes do |t|
      t.references :product, null: false, foreign_key: true
      t.string :code, null: false
      t.timestamps
    end
    add_index :barcodes, :code, unique: true
  end
end
