class CreateFacturas < ActiveRecord::Migration[8.0]
  def change
    create_table :facturas do |t|
      t.integer :cliente_id, null: false
      t.decimal :monto_total, precision: 15, scale: 2, null: false
      t.datetime :fecha_emision, null: false
      t.text :detalles

      t.timestamps
    end

    add_index :facturas, :cliente_id
    add_index :facturas, :fecha_emision
  end
end
