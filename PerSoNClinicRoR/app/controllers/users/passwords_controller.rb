class Users::PasswordsController < Devise::PasswordsController

  def update
    self.resource = resource_class.reset_password_by_token(resource_params)
    yield resource if block_given?

    if resource.errors.empty?
      resource.unlock_access! if unlockable?(resource)
      if resource.is_admin?
        flash_message = resource.active_for_authentication? ? :updated : :updated_not_active
        set_flash_message(:notice, flash_message) if is_flashing_format?
        sign_in(resource_name, resource)
        respond_with resource, location: after_sign_in_path_for(resource)
      else
        # set_flash_message(:notice, :updated_not_active) if is_flashing_format?
        flash[:success] = "Your password has been reset successfully. Please use new password to login from PerSoN mobile app."
        respond_with resource, location: after_resetting_password_path_for(resource)
      end
      
    else
      respond_with resource
    end
  end
  protected
  def after_sending_reset_password_instructions_path_for(resource_name)
  	# Devise.sign_in_after_reset_password = false
    new_user_session_path
  end

  def after_resetting_password_path_for(resource_name)
    # Devise.sign_in_after_reset_password = false
    edit_user_password_path(reset_password_token: "success")
  end
end