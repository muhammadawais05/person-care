class RelationshipType < ActiveRecord::Base
	has_many :user_circle_roles, :class_name => "user_circle_role", :foreign_key => "relationship_type_id"
end
