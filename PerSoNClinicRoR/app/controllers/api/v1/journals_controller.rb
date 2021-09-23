include Api::V1::JournalsHelper

class Api::V1::JournalsController < Api::V1::BaseController
  def index
    message = valid_journal_params(params[:start_date], params[:end_date])
    if message.blank?
      start_date = DateTime.strptime(params[:start_date], "%m/%d/%Y").beginning_of_day
      end_date = DateTime.strptime(params[:end_date], "%m/%d/%Y").end_of_day
      time_zone = current_user.time_zone
      data = Journal.select(:id, :title, :content, :created_at).order("created_at ASC").where(:user_id => current_user.id, :created_at => start_date..end_date).group_by{|j| j.created_at.in_time_zone(time_zone).to_date}
      if data.blank?
        failure_response("No records found")
      else
        render :json => {status: "success", code: 200,  message: "Record found.", meta: nil, data:data}
      end
    else
      failure_response(message)
    end
  end

  def create
    message = validate_journal_params(params[:title], params[:content], params[:location], params[:journal_answers])
    if message.blank?
      healthcoach_user_id= nil
      healthcoach_user_id = User.where("Id = ?", current_user.id).first.healthcoach_user_id

      journal = Journal.new(
        user_id: current_user.id,
        title: params[:title],
        content: params[:content],
        location: params[:location],
        healthcoach_user_id: healthcoach_user_id,
        healthcoach_indicator: params[:healthcoach_indicator]
      )
      journal_answers = eval(params[:journal_answers])
      journal_question_ids = JournalQuestion.all.pluck(:id)
      journal_answers.keys.each do |k|
        if journal_question_ids.include?(k)

          journal.journal_answers << JournalAnswer.new(journal_question_id: k, answer: journal_answers[k])

        else
          message = "Invalid journal answer keys."
        end
      end
      if message.blank?
        if journal.save
          success_response("Journal created successfully", nil, journal, JournalSerializer)
        else
          failure_response(journal.errors.full_messages.first.to_s)
        end
      else
        failure_response(message)
      end
    else
      failure_response(message)
    end
  end

  def show
    data = Journal.where(user_id: current_user.id, id: params[:id]).first
    if data.blank?
      failure_response("No records found")
    else
      success_response("Record found.", nil, data, JournalSerializer)
    end
  end
end
