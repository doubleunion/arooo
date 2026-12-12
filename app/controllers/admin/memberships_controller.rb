class Admin::MembershipsController < ApplicationController
  before_action :ensure_admin

  def index
    @all_members = User
      .all_members
      .includes(:profile)
      .includes(:door_code)
      .order_by_state

    respond_to do |format|
      format.html
      format.json { render json: @all_members.as_json(include: :profile) }
    end
  end

  def update
    user = User.find(params[:id])

    flash[:message] = if user.update!(user_params)
      "#{user.name} updated."
    else
      "Whoops! #{user.errors.full_messages.to_sentence}"
    end

    redirect_to admin_memberships_path
  end

  def change_membership_state
    user = User.find(params[:id])

    allowed_updated_state = User.state_machine.states.map(&:name).find do |allowed|
      allowed.to_s == params.dig(:user, :updated_state)
    end
    unless allowed_updated_state
      raise ArgumentError.new("Unrecognized user state: #{params.dig(:user, :updated_state)}")
    end
    action_method = user.method("make_#{allowed_updated_state}")

    transitioned = action_method.call
    if transitioned && allowed_updated_state.to_s == "key_member"
      MemberStatusMailer.new_key_member(user).deliver_now
    end

    flash[:message] = if transitioned
      "#{user.name} is now a #{user.state.humanize.downcase}."
    else
      "Whoops! #{user.errors.full_messages.to_sentence}"
    end

    redirect_to admin_memberships_path
  end

  def make_admin
    user = User.find(params[:id])
    user.make_admin!
    flash[:message] = "#{user.name} is now an admin"
    redirect_to admin_memberships_path
  end

  def unmake_admin
    user = User.find(params[:id])
    user.unmake_admin!
    flash[:message] = "#{user.name} is now NOT an admin"
    redirect_to admin_memberships_path
  end

  private

  def user_params
    params.require(:user).permit(:is_scholarship)
  end
end
