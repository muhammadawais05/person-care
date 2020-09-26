class UserCircleRoleSerializer < ActiveModel::Serializer
  attributes :id
  has_one :user
  has_one :role
  has_one :relationship_type
end
