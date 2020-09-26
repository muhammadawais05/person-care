class GoalMethod < ActiveRecord::Base
	has_many :goal_settings

	def excel_name
		if self.name == "Cut out 25% each week"
			"25% week"
		elsif self.name == "Cut out 1 cig/day"
			"cig a day"
		elsif self.name == "Pick quit date and drop my cig use evenly"
			"gradual"
		elsif self.name == "Cut out 1 cig a week"
			"cig a week"
		elsif self.name =="Drop down all at once"
			"all at once"
		end
	end
end
