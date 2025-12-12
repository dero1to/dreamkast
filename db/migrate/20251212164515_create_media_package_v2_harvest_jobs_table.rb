class CreateMediaPackageV2HarvestJobsTable < ActiveRecord::Migration[7.1]
  def up
    create_table :media_package_v2_harvest_jobs do |t|
      t.belongs_to :conference, null: false, foreign_key: true, type: :bigint
      t.belongs_to :media_package_v2_origin_endpoint, null: false, foreign_key: true, type: :bigint
      t.belongs_to :talk, null: false, foreign_key: true, type: :bigint
      t.string :job_id
      t.string :status
      t.datetime :start_time
      t.datetime :end_time
      t.timestamps
    end

    add_index :media_package_v2_harvest_jobs, :job_id
  end

  def down
    drop_table :media_package_v2_harvest_jobs
  end
end
