# frozen_string_literal: true

class AddOgTypeToPages < ActiveRecord::Migration[6.0]
  def change
    add_column :maglev_pages, :og_type, :string, null: true
  end
end
