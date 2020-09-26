class CustomAuthFailure < Devise::FailureApp
  def respond
  	if request.format == :json
      json_failure
    else
      super
    end
  end 

  def json_failure
    self.status = 401
    self.content_type = 'json'
    body = {status: "failure", code: 401,  message: "Invalid email or password.", data: nil}
    self.response_body = body.to_json
  end
end