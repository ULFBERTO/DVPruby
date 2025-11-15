class CreateClientes < ActiveRecord::Migration[8.0]
  def change
    create_table :clientes do |t|
      t.string :nombre_razon_social, null: false
      t.string :identificacion, null: false
      t.string :correo
      t.string :direccion

      t.timestamps
    end

    add_index :clientes, :identificacion, unique: true
  end
end
