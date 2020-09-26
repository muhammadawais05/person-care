include Api::V1::CirclesHelper
class Api::V1::CirclesController < Api::V1::BaseController
	before_filter lambda{ can_manage_circle(params[:id]) }, except: [:index, :activate_deactivate_member]
		before_filter lambda{ can_manage_circle(params[:circle_id]) }, only: [:activate_deactivate_member]

	def index
		circles = current_user.user_circle_roles

		if circles.blank?
			failure_response("No records found")
		else
			success_array_response("Record found", nil, circles, UserCircleRoleSerializer)
		end
	end

	def invite
		if params[:invitees].blank?
			message = "Invitees can not be blank."
		else
			invitees = params[:invitees].split(",").map(&:strip).map(&:downcase)
			message = valid_invitees_data(invitees)
		end
		if message.blank?
			circle = Circle.where(id: params[:id]).first
			message = "Invalid circle id." if circle.blank?
		end
		if message.blank?
			invitees.each do |email|
				circle.invite_support_members(email, current_user)
			end
			success_message_response("Invitation emails will be sent to the invitees in a few minutes.")
		else
			failure_response(message)
		end
	end

	def members
		members = UserCircleRole.where(circle_id: params[:id]).sort {|a,b| b.user.name <=> a.user.name}
		if members.blank?
			failure_response("No records found")
		else
			success_array_response("Record found", nil, members, UserCircleRoleSerializer)
		end
	end

	def activate_deactivate_member
		ucr = UserCircleRole.where(circle_id: params[:circle_id], user_id: params[:id])
		unless ucr.blank?
			@user = ucr.first.user
			begin
			  if request.method == 'DELETE'
                            success_message = "User deleted"
			    @user.update_attribute(:account_status_id, AccountStatus.deleted_id)
			  elsif request.method == 'POST'
			    unless @user.encrypted_password.blank?
                              success_message = "User activated"
			      @user.update_attribute(:account_status_id, AccountStatus.active_id)
			    else
			      failure_response("Operation not permitted as the member is not yet registered")
			      return
			    end
			  end
		   	  @user.deliver_account_status_details
			  members = UserCircleRole.where(circle_id: params[:circle_id]).sort {|a,b| b.user.name <=> a.user.name}
			  success_array_response(success_message, nil, members, UserCircleRoleSerializer)
			rescue => e
			  Rails.logger.error "Unable to activate/deactivate member_id #{@user.id}: #{e.message}"
			  failure_response("An error occurred while processing your request")
			end
		else
			failure_response("No such member exists in your circle")
		end
	end
	
end
