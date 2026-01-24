class CreateOrders < ActiveRecord::Migration[8.1]
  def change
    create_table :orders do |t|
      t.float :customer_lat
      t.float :customer_long
      t.string :company_id
      t.string :tracking_id
      t.float :outlet_lat
      t.float :outlet_long
      t.string :order_status
      t.string :tracking_status

      t.timestamps
    end
  end
end
