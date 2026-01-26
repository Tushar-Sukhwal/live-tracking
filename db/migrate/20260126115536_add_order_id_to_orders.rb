class AddOrderIdToOrders < ActiveRecord::Migration[8.1]
  def change
    add_column :orders, :order_id, :string
  end
end
