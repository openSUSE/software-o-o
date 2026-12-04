class CreateRepositories < ActiveRecord::Migration[7.0]
  def change
    create_table :repositories do |t|
      t.string :url
      t.string :type
      t.string :revision
      t.references :distribution

      t.timestamps
    end
  end
end
