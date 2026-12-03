module Api
  module V1
    class ArticleVotesController < VotesController
      private
        def target
          @target ||= Article.find(params[:article_id])
        end
    end
  end
end
