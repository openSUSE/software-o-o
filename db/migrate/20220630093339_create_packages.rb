class CreatePackages < ActiveRecord::Migration[7.0]
  def change
    create_table :packages do |t|
      t.string :name
      t.string :title
      t.string :url
      t.string :summary
      t.text :description
      t.string :license
      t.string :version
      t.string :release
      t.string :architectures
      t.string :source_rpm
      t.string :size_installed
      t.string :size_package
      t.string :build_time
      t.string :location
      t.string :repository_revision
      t.integer :weight, default: 100
      t.boolean :appstream, default: false
      t.references :repository

      t.timestamps
    end
  end
end
