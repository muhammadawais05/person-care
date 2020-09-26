class WeathersSerializer < ActiveModel::Serializer
 attributes :location_key,:forecast_date,:zipcode, :weather_category,:city,:max_temperature,:min_temperature,:indices,:pain_name,:pain_value,:pain_ascending,:pain_category

end
