class ForumMediaView < ActiveRecord::Base
belongs_to :user
belongs_to :forum
end
