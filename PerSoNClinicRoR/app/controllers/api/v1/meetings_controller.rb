class Api::V1::MeetingsController < Api::V1::BaseController
  layout 'ios-app'

  def show

    @meeting = current_user.meetings.find_by_id(params[:id])
    @current_user_id = current_user.id
  end
end
