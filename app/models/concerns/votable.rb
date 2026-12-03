# An Article or Comment that users can like or dislike. Its votes live in
# "<Model>Vote" (ArticleVote, CommentVote), keyed by "<model>_id" and user_id.
module Votable
  extend ActiveSupport::Concern

  included do
    # The foreign key cascades, so delete_all is only for in-Ruby destroys.
    has_many :votes, class_name: "#{name}Vote", dependent: :delete_all
  end
end
