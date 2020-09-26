class CircleSerializer < ActiveModel::Serializer
  attributes :id

  # has_many :users, through: :user_circle_roles, :key=> :shared_with_users
end
