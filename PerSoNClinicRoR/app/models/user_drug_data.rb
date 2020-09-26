class UserDrugData < ActiveRecord::Base
	belongs_to :user

	def self.money_jar(user_id, start_date, current_consumption, cost_per_unit)
		current_date = self.current_date(user_id)
		if start_date > current_date
			money_jar = 0
		else
			duration = (current_date - start_date).to_i + 1
			origilal_consumption = self.origilal_consumption(user_id, start_date)
			expected_consumption = (duration * current_consumption)
			money_jar = (expected_consumption - origilal_consumption) * cost_per_unit
			money_jar = 0 if money_jar < 0
		end
			money_jar
	end

	def self.origilal_consumption(user_id, start_date)
		self.where("user_id = ? AND event_date >= ?", user_id, start_date).sum(:consumption_count)
	end

	def self.weekly_report(goal_setting, start_date, weekly_percentage_of_success = false)
		current_date = self.current_date(goal_setting.user_id)
		if start_date.blank?
			# start_date = get_start_date(goal_setting)
			# end_date = start_date.to_date + 6.days
			end_date = current_date
			start_date = end_date - 13.days
			target_count_date = nil
		else
			start_date = start_date.to_date # - 1.days
			end_date = start_date.to_date + 6.days
			target_count_date = start_date
		end

		data = Hash.new
		total_target = get_total_target(goal_setting, target_count_date)
		total_consumption = get_total_consumption(goal_setting, target_count_date, end_date)
		start_date.to_date.upto(end_date.to_date) do |date|
			date_report = Hash.new
			date_report = report_by_date(goal_setting, date)
			data[date] = date_report
		end
		total_reduces = get_total_reduces(goal_setting, total_consumption)
		if weekly_percentage_of_success
			weekly_percentage_of_success = get_weekly_percentage_of_success(goal_setting, total_target)
		end
		{total_targets: total_target, total_consumptions: total_consumption, total_reduces: total_reduces, percentage_of_success: weekly_percentage_of_success,  weekly_data: data}
	end

	def self.get_start_date(goal_setting)
		current_date = self.current_date(goal_setting.user_id)
		num = (current_date - goal_setting.goal_start_date).to_i / 7
		goal_setting.goal_start_date + num.weeks
	end

	def self.report_by_date(goal_setting, date)
		report = self.where(user_id: goal_setting.user_id, event_date: date).first
		if report.blank?
			{event_day: date.strftime("%a"), target_count: get_target_count(goal_setting, date), consumption_count: nil, restricted_count: nil}
		else
			{event_day: date.strftime("%a"), target_count: get_target_count(goal_setting, date), consumption_count: report.consumption_count, restricted_count: report.restricted_count}
		end
	end

	def self.get_target_count(goal_setting, date)
		if goal_setting.goal_start_date > date
			gs = GoalSetting.where("goal_start_date <= ? AND goal_end_date >= ? AND user_id =?", date, date, goal_setting.user_id).order("created_at DESC").first
			goal_setting = gs unless gs.blank?
		end


		tc = case(goal_setting.goal_method.name)
		when "Cut out 25% each week"
			cut_25_percentage_per_week(goal_setting, date)
		when "Cut out 1 cig/day"
			cut_1_cig_per_day(goal_setting, date)
		when "Pick quit date and drop my cig use evenly"
			cut_cig_use_evenly(goal_setting, date)
		when "Cut out 1 cig a week"
			cut_1_cig_per_week(goal_setting, date)
		when "Drop down all at once"
			cut_all_at_once(goal_setting, date)
		end
		if tc.to_i < 0
			tc = 0
		end
		tc
	end

	def self.cut_1_cig_per_day(goal_setting, date)
		if goal_setting.goal_start_date > date
			target_count = goal_setting.current_consumption
		else
			
			n = goal_setting.current_consumption
			ge = goal_setting.goal_end_date
			gc = goal_setting.target_rate
			gs = goal_setting.goal_start_date
			dg = date.to_date
			d = (goal_setting.current_consumption - gc) - 1
			d = 1 if d < 1
			c = n - gc
			cr = c.to_f/d.to_f
			target_count = (n- ((dg - gs).to_f * cr)).nan? ? 0 : (n - ((dg - gs).to_f * cr)).ceil

			if target_count.to_i < goal_setting.target_rate
				target_count = goal_setting.target_rate
			end
		end
		target_count
	end

	def self.cut_25_percentage_per_week(goal_setting, date)
		if goal_setting.goal_start_date > date
			target_count = goal_setting.current_consumption
		else
			d = 27
			n = goal_setting.current_consumption
			ge = goal_setting.goal_end_date
			gc = goal_setting.target_rate
			gs = goal_setting.goal_start_date
			dg = date.to_date
			c = n - gc
			cr = c.to_f/d.to_f
			target_count = (n- ((dg - gs).to_f * cr)).ceil

			if target_count.to_i < goal_setting.target_rate
				target_count = goal_setting.target_rate
			end
		end
		target_count
	end

	def self.cut_1_cig_per_week(goal_setting, date)
		if goal_setting.goal_start_date > date
			target_count = goal_setting.current_consumption
		else
			
			n = goal_setting.current_consumption
			ge = goal_setting.goal_end_date
			gc = goal_setting.target_rate
			gs = goal_setting.goal_start_date
			dg = date.to_date
			d = ((goal_setting.current_consumption - gc) * 7) - 1
			c = n - gc
			cr = c.to_f/d.to_f
			target_count = (n- ((dg - gs).to_f * cr)).ceil
			
			if target_count.to_i < goal_setting.target_rate
				target_count = goal_setting.target_rate
			end
		end
		target_count
	end

	def self.cut_cig_use_evenly(goal_setting, date)
		if goal_setting.goal_start_date > date
			target_count = goal_setting.current_consumption
		elsif goal_setting.goal_end_date <= date
			target_count = goal_setting.target_rate
		else
			n = goal_setting.current_consumption
			ge = goal_setting.goal_end_date
			gc = goal_setting.target_rate
			gs = goal_setting.goal_start_date
			d = ge - gs

			dg = date.to_date
			c = n - gc
			cr = c.to_f/d.to_f
			target_count = (n- ((dg - gs).to_f * cr)).ceil
		end
		target_count
	end

	def self.cut_all_at_once(goal_setting, date)
		if goal_setting.goal_start_date > date
			target_count = goal_setting.current_consumption
		else
			target_count = 0
		end
		target_count
	end

	def self.monthly_report(goal_setting, start_date)
		current_date = self.current_date(goal_setting.user_id)
		if start_date.blank?
			start_date = goal_setting.goal_start_date
		end
		if goal_setting.goal_end_date > current_date
			end_date = goal_setting.goal_end_date
		else
			end_date = current_date
		end

		total_target = get_target_for_monthly_report(goal_setting)
		total_consumption = 0
		i = 1
		data = Hash.new
		while start_date <= end_date do
			weekly_report = weekly_report(goal_setting, start_date, false)
			data[i.to_s+" week"] = {target_count: weekly_report[:total_targets], consumption_count: weekly_report[:total_consumptions], restricted_count: weekly_report[:total_reduces]}
			total_consumption = total_consumption + weekly_report[:total_consumptions].to_i

			start_date = start_date + 7.days
			i = i + 1
		end
		monthly_percentage_of_success = get_monthly_percentage_of_success(goal_setting)
		monthly_report = {total_targets: total_target, total_consumptions: total_consumption, total_reduces: (total_target - total_consumption), percentage_of_success: monthly_percentage_of_success,  weekly_data: data}
	end

	def self.get_weekly_percentage_of_success(goal_setting, total_target)
		last_week_data = get_last_week_data(goal_setting)
		consumption_count = goal_setting.current_consumption * 7
		((consumption_count - last_week_data[:total_consumptions].to_i).to_f / (consumption_count - total_target)) * 100
	end

	def self.get_last_week_data(goal_setting)
		start_date = get_last_week_start_date(goal_setting)
		weekly_report(goal_setting, start_date, false)
	end

	def self.get_last_week_start_date(goal_setting)
		get_start_date(goal_setting) - 7.days
	end

	def self.get_monthly_percentage_of_success(goal_setting)
		last_week_data = get_last_week_data(goal_setting)
		consumption_count = goal_setting.current_consumption * 7
		total_target = goal_setting.target_rate.to_i * 7
		((consumption_count - last_week_data[:total_consumptions].to_i).to_f / (consumption_count - total_target)) * 100
	end

	def self.get_edit_selfreport_data(user_id, start_date, end_date)
		data = Hash.new
		start_date.to_date.upto(end_date.to_date) do |date|
			udd = self.where(user_id: user_id, event_date: date).first
			data[date.strftime("%m/%d")] = get_edit_selfreport_data_by_date(udd, date)
		end
		data
	end

	def self.get_edit_selfreport_data_by_date(udd, date)
		if udd.blank?
			{event_date: date, consumption_count: nil}
		else
			{event_date: udd.event_date, consumption_count: udd.consumption_count}
		end
	end

	def self.get_daily_goal(goal_setting, event_date)
		goal_setting.blank? ? "N/A" : self.get_target_count(goal_setting, event_date)
	end

	def self.totay_target(goal_setting)
		current_date = self.current_date(goal_setting.user_id)
		get_target_count(goal_setting, current_date).to_i
	end

	def self.get_total_target(goal_setting, start_date)
		current_date = self.current_date(goal_setting.user_id)
		if goal_setting.goal_start_date > current_date
			total_target = goal_setting.current_consumption * 7
		else
			if start_date.blank?
				start_date = get_this_week_start_date(goal_setting)
			end
			
			end_date = start_date + 6.days
			total_target = 0
			start_date.to_date.upto(end_date.to_date) do |date|
				total_target = total_target + get_target_count(goal_setting, date)
			end
		end
		total_target
	end

	def self.get_this_week_start_date(goal_setting)
		current_date = self.current_date(goal_setting.user_id)
		d = (current_date - goal_setting.goal_start_date).to_i
		a = (d / 7).to_i
		start_date  = goal_setting.goal_start_date + (a * 7)
	end

	def self.get_total_consumption(goal_setting, start_date, end_date)
		if start_date.blank?
			start_date = get_this_week_start_date(goal_setting)
		end
		consumption_count = 0
		start_date.to_date.upto(end_date.to_date) do |date|
			consumption_count = consumption_count + get_consumption_of_date(goal_setting, date).to_i
		end
		consumption_count
	end

	def self.get_consumption_of_date(goal_setting, date)
		report = self.where(user_id: goal_setting.user_id, event_date: date).first
		consumption_count = report.blank? ? 0 : report.consumption_count
	end

	def self.get_total_reduces(goal_setting, total_consumption)
		(goal_setting.current_consumption * 7) - total_consumption
	end

	def self.get_target_for_monthly_report(goal_setting)
		current_date = self.current_date(goal_setting.user_id)
		if goal_setting.goal_start_date > current_date
			total_target = goal_setting.current_consumption * 7
		else
			((current_date - goal_setting.goal_start_date).to_i  + 1) * goal_setting.current_consumption
		end
	end

	def self.get_daily_goal_for_report(goal_setting, event_date)
		if goal_setting.blank?
			t = 0
		else
		  t = self.get_daily_goal(goal_setting, event_date)
		end
		t
	end


	def self.weekly_report_without_goal_setting(user_id)
		current_date = self.current_date(user_id)
		end_date = current_date
		start_date = end_date - 13.days

		data = Hash.new
		# total_target = get_total_target(goal_setting, target_count_date)
		total_consumption = get_total_consumption_without_goal_setting(user_id, start_date, end_date)
		start_date.to_date.upto(end_date.to_date) do |date|
			date_report = Hash.new
			date_report = report_by_date_without_goal_setting(user_id, date)
			data[date] = date_report
		end

		{total_targets: "N/A", total_consumptions: total_consumption, total_reduces: "N/A", percentage_of_success: "N/A",  weekly_data: data}
	end

	def self.report_by_date_without_goal_setting(user_id, date)
		report = self.where(user_id: user_id, event_date: date).first
		if report.blank?
			{event_day: date.strftime("%a"), target_count: "N/A", consumption_count: nil, restricted_count: nil}
		else
			{event_day: date.strftime("%a"), target_count: "N/A", consumption_count: report.consumption_count, restricted_count: report.restricted_count}
		end
		
	end

	def self.get_total_consumption_without_goal_setting(user_id, start_date, end_date)
		consumption_count = 0
		start_date.to_date.upto(end_date.to_date) do |date|
			consumption_count = consumption_count + get_consumption_of_date_without_goal_setting(user_id, date).to_i
		end
		consumption_count
	end

	def self.get_consumption_of_date_without_goal_setting(user_id, date)
		report = self.where(user_id: user_id, event_date: date).first
		consumption_count = report.blank? ? 0 : report.consumption_count
	end

	def self.monthly_report_without_goal_setting(user_id)
		current_date = self.current_date(user_id)
		user = User.where(id: user_id).first
		invitation_accepted_date = user.invitation_accepted_at.in_time_zone(user.time_zone).to_date
		start_date = invitation_accepted_date
		end_date = current_date


		# total_target = get_target_for_monthly_report(goal_setting)
		total_consumption = 0
		i = 1
		data = Hash.new
		while start_date <= end_date do
			weekly_report = weekly_report_without_goal_setting(user_id)
			data[i.to_s+" week"] = {target_count: "N/A", consumption_count: weekly_report[:total_consumptions], restricted_count: "N/A"}
			total_consumption = total_consumption + weekly_report[:total_consumptions].to_i

			start_date = start_date + 7.days
			i = i + 1
		end
		# monthly_percentage_of_success = get_monthly_percentage_of_success(goal_setting)
		monthly_report = {total_targets: "N/A", total_consumptions: total_consumption, total_reduces: "N/A", percentage_of_success: "N/A",  weekly_data: data}
		
	end

	def self.current_date(user_id)
	  Time.now.in_time_zone(User.where(id: user_id).first.time_zone).to_date
        end
end
