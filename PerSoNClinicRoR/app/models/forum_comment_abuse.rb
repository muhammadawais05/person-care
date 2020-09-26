class ForumCommentAbuse < ActiveRecord::Base
   belongs_to :forum
   belongs_to :user

   validates :forum_id, presence: true
   validates :user_id, presence: true 
end
