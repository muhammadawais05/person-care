class Abuse < ActiveRecord::Base

	belongs_to :wall
	belongs_to :user

	validates :wall_id, presence: true
	validates :user_id, presence: true
end
