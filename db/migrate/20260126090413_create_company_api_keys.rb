class CreateCompanyApiKeys < ActiveRecord::Migration[8.1]
  def change
    create_table :company_api_keys do |t|
      t.uuid :api_key
      t.boolean :is_active
      t.string :company_id
      t.string :access_level

      t.timestamps
    end
  end
end
