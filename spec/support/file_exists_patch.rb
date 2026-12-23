# Ruby 3.2 removed File.exists?, which stripe-ruby-mock 2.5.8 still calls.
# Remove this once stripe-ruby-mock is upgraded.
unless File.respond_to?(:exists?)
  def File.exists?(path)
    exist?(path)
  end
end
