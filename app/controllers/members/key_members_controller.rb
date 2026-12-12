class Members::KeyMembersController < Members::MembersController
  def edit
  end

  def update
    if agreements_missing?
      flash[:error] = "You must agree to the statements below to become a key member."
      return render :edit
    elsif current_user.member?
      current_user.update!(key_member_agreement: true)
      flash[:message] = "Thank you for requesting key membership! A membership coordinator will review your request and be in touch soon."
    else
      flash[:error] = "Only members can become key members. If you'd like to change your membership status, email #{MEMBERSHIP_EMAIL}".html_safe
    end

    redirect_to members_root_path
  end

  private

  def agreements_missing?
    return true if params[:agreements].nil?

    agreements = params[:agreements]
    !agreements.values.all?("1")
  end
end
