# Shared by ArticleVote and CommentVote: one like or dislike per user per
# target, never on the user's own content.
module Vote
  extend ActiveSupport::Concern

  CHOICES = { like: 1, dislike: -1 }.freeze

  included do
    belongs_to :user
    # validate: an unknown value ("love") is a validation error, not an ArgumentError.
    enum :choice, CHOICES, validate: true

    validate :not_own_content
  end

  private
    # Includers define #target, the voted-on Article or Comment.
    def not_own_content
      if target && user_id == target.user_id
        errors.add(:choice, "can't be on your own #{target.model_name.human.downcase}")
      end
    end
end
