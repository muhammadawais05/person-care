class Api::V1::MeetingsController < ActionController::Base
  layout 'ios-app'
  respond_to :html

  def show
    current_user = User.first
    @meeting = current_user.meetings.find_by_id(params[:id])
    @current_user_id = current_user.id

    respond_to do |format|
      format.html
    end
  end
end
