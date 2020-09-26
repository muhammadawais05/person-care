class AccountStatus < ActiveRecord::Base
	
	has_many :users, :foreign_key => "account_status_id"

	def self.active_id
		self.where(name: "Active").first.id
	end

	def self.deactive_id
		self.where(name: "Deactive").first.id
	end

	def self.deleted_id
		self.where(name: "Deleted").first.id
	end
end
