class AdminController < ApplicationController
  before_action :ensure_admin

  def applications
    @to_approve = Application.to_approve
    @to_reject = Application.to_reject
    @unknown = Application.not_enough_info
  end

  def approve
    @application = Application.find(application_params[:id])
    transition_application(:approve, "Successfully approved #{@application.user.name}!")
  end

  def reject
    @application = Application.find(application_params[:id])
    transition_application(:reject, "Successfully rejected #{@application.user.name}.")
  end

  def new_members
    @new_members = User.new_members.reorder(:last_stripe_charge_succeeded)
  end

  def setup_complete
    user = User.find(user_params[:id])
    user.setup_complete = true
    if user.save
      ApplicationsMailer.member_access(user.application).deliver_now
    else
      flash[:message] = "Whoops! #{user.errors.full_messages.to_sentence}"
    end
    redirect_to admin_new_members_path
  end

  def save_membership_note
    user = User.find(user_params[:id])
    user.membership_note = user_params[:membership_note]

    respond_to do |format|
      if user.save
        # format.json { render json: {user_id: user.id} }
        format.html { redirect_to admin_new_members_path, notice: "Note saved!" }
      else
        # format.json { render json: {user_id: user.id} }
        format.html { redirect_to admin_new_members_path, notice: "Whoops! #{user.errors.full_messages.to_sentence}" }
      end
    end
  end

  def dues
    @all_members = User.all_members
    @members_without_dues = User.no_stripe_dues
  end

  protected

  def members_page?
    false
  end

  private

  # Transitions an application (approve/reject) in response to a request.
  # HTML keeps the previous full-page behaviour (redirect on success,
  # re-render the index on failure); JS/JSON requests update the row in
  # place so the admin applications page does not need a refresh to
  # process the next application.
  def transition_application(event, success_message)
    transitioned = @application.public_send(event)
    @success = transitioned && @application.save

    if @success
      @message = success_message
      flash[:message] = success_message
      respond_to do |format|
        format.html { redirect_to admin_applications_path }
        format.js { render :application_transition }
        format.json { render json: {id: @application.id, state: @application.state, message: @message}, status: :ok }
      end
    else
      if @application.errors.empty?
        @application.errors.add(:base, "the application could not be #{event}d")
      end
      @message = "Whoops! #{@application.errors.full_messages.to_sentence}"
      flash[:error] = @message
      respond_to do |format|
        format.html {
          @to_approve = Application.to_approve
          @to_reject = Application.to_reject
          @unknown = Application.not_enough_info
          render :applications
        }
        format.js { render :application_transition }
        format.json { render json: {id: @application.id, state: @application.state, errors: @application.errors.full_messages}, status: :unprocessable_entity }
      end
    end
  end

  def application_params
    params.require(:application).permit(:id)
  end

  def user_params
    params.require(:user).permit(:id, :membership_note)
  end

  def find_member
    @user = User.find(params[:user][:id])
  end
end
