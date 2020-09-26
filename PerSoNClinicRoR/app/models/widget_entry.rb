class WidgetEntry < ActiveRecord::Base

	def self.add_entry(user_id, circle_id, goal_setting_id, activity, event_date, entry_count, location, consumption_count)
		self.create user_id: user_id, circle_id: circle_id, goal_setting_id: goal_setting_id, activity: activity, event_date: event_date, entry_count: entry_count, location: location, consumption_count: consumption_count
	end
end
