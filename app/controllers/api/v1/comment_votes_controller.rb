module Api
  module V1
    class CommentVotesController < VotesController
      private
        def target
          @target ||= Comment.find(params[:comment_id])
        end
    end
  end
end
