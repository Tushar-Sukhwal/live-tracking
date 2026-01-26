class CreateDeliveryBoyApiKeys < ActiveRecord::Migration[8.1]
  def change
    create_table :delivery_boy_api_keys do |t|
      t.uuid :api_key
      t.boolean :is_active
      t.string :tracking_id

      t.timestamps
    end
  end
end
