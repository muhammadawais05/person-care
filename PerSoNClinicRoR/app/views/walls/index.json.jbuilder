json.array!(@walls) do |wall|
  json.extract! wall, :id, :parent_id, :from_user_id, :circle_id, :content, :location, :shared_with, :threat_id
  json.url wall_url(wall, format: :json)
end
