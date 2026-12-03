class ArticleVote < ApplicationRecord
  include Vote

  belongs_to :article

  private
    def target = article
end
