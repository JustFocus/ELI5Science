class CommentVote < ApplicationRecord
  include Vote

  belongs_to :comment

  private
    def target = comment
end
