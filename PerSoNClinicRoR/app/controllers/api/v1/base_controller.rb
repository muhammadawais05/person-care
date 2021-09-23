class Api::V1::BaseController < ApplicationController
  skip_before_action :verify_authenticity_token, :authenticate_user!, :check_admin_user
  before_action :current_user, :is_active_user?
  # doorkeeper_for :all
  before_action :doorkeeper_authorize!
  include Calendarable

  private

  def current_user
    if doorkeeper_token
      @current_user ||= User.find(doorkeeper_token.resource_owner_id)
    end
    if @current_user.blank?
      render :json => {status: "failure", code: "401",  message: "Unauthorised.", meta:nil, data: nil}
    else
      @current_user
    end
  end

  def is_active_user?
    if current_user.is_deactive?
      # failure_response("Your account is deactive.")
      formated_response("forbidden", 403, "Your account is deactivated.", nil, nil)
    elsif current_user.is_deleted?
      # failure_response("Your account is deactivated.")
      formated_response("forbidden", 403, "Your account is deactivated.", nil, nil)
    end
  end

  def can_manage_circle(circle_id)
    unless circle_member(circle_id)
      failure_response("Your are not authorized to access this data.")
    end
  end

  def circle_member(circle_id)
    UserCircleRole.where("circle_id = ? AND user_id = ?", circle_id, current_user.id).blank? ? false : true
  end

  def success_message_response(message)
    formated_response("success", 200, message, nil, nil)
  end

  def success_array_response(message, meta, data, serializer)
    formated_response("success", 200, message, meta, ActiveModel::ArraySerializer.new(data, each_serializer: serializer, :root => false, :scope => current_user, :scope_name => :current_user))
  end

  def success_response(message, meta, data, serializer)
    formated_response("success", 200, message, meta, serializer.new(data, :root => false, :scope => current_user, :scope_name => :current_user))
  end

  def failure_response(message)
    formated_response("failure", 422, message, nil, nil)
  end

  def formated_response(status, code, message, meta, data)
    render :json => {status: status, code: code,  message: message, meta: meta, data: data}
  end
end
