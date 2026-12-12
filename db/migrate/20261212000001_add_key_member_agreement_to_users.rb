class AddKeyMemberAgreementToUsers < ActiveRecord::Migration[6.1]
  def change
    add_column :users, :key_member_agreement, :boolean, default: false
  end
end
