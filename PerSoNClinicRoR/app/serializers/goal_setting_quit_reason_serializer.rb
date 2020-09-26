class GoalSettingQuitReasonSerializer < ActiveModel::Serializer
  attributes :id, :quit_reason_id, :quit_reason

  def quit_reason
  	object.quit_reason.name
  end
end
