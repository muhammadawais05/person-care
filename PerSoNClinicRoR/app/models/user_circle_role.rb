class UserCircleRole < ActiveRecord::Base
	belongs_to :user
	belongs_to :role
	belongs_to :circle
	belongs_to :relationship_type
	validates :user_id, presence: true

	before_create :delete_record


	def role_name
		self.role.name
	end

	def user_name
		self.user.name unless self.user.blank?
	end

	def delete_record
		UserCircleRole.where(user_id: self.user_id, circle_id: self.circle_id).delete_all
	end

	def relationship
		self.relationship_type.name unless self.relationship_type_id.blank?
	end

	def status
		self.user.account_status.name unless self.user.blank?
	end
end
