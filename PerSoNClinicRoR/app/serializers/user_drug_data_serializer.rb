class UserDrugDataSerializer < ActiveModel::Serializer
  attributes :id, :user_id, :circle_id,:goal_setting_id, :event_date, :target_count, :consumption_count, :restricted_count, :location
end
