class Role < ActiveRecord::Base
	has_many :user_circle_roles, :dependent => :destroy

	def self.patient_id
		self.where(name: "Patient").first.id
	end

	def self.support_member_id
		self.where(name: "Support Member").first.id
	end
end
