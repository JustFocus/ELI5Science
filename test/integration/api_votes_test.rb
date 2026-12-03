require "test_helper"

# PUT/DELETE /api/v1/articles/:article_id/vote and /api/v1/comments/:comment_id/vote,
# and the "votes" object on articles, summaries and comments (docs/api.md).
class ApiVotesTest < ActionDispatch::IntegrationTest
  NO_VOTES = { "likes" => 0, "dislikes" => 0, "mine" => nil }.freeze

  # rockets is owned by guest; comments(:first) on it by ada.
  def rockets = articles(:rockets)
  def adas_comment = comments(:first)

  def article_vote_path(article = rockets) = "/api/v1/articles/#{article.id}/vote"
  def comment_vote_path(comment = adas_comment) = "/api/v1/comments/#{comment.id}/vote"

  { "article" => :article_vote_path, "comment" => :comment_vote_path }.each do |kind, path_method|
    test "#{kind}: PUT like returns 200 with the fresh tally and stores one vote" do
      log_in_as users(:no_expertise)
      api_put send(path_method), { value: "like" }
      assert_response :ok
      assert_shape ApiTestHelper::VOTES_SHAPE, response.parsed_body
      assert_equal({ "likes" => 1, "dislikes" => 0, "mine" => "like" }, response.parsed_body)
    end

    test "#{kind}: PUT is idempotent, switching replaces the vote, DELETE clears it" do
      log_in_as users(:no_expertise)
      path = send(path_method)
      2.times { api_put path, { value: "like" } }
      assert_equal({ "likes" => 1, "dislikes" => 0, "mine" => "like" }, response.parsed_body)

      api_put path, { value: "dislike" }
      assert_equal({ "likes" => 0, "dislikes" => 1, "mine" => "dislike" }, response.parsed_body)

      delete path
      assert_response :ok
      assert_equal NO_VOTES, response.parsed_body
      delete path
      assert_response :ok
      assert_equal NO_VOTES, response.parsed_body
    end

    test "#{kind}: counts include other users' votes, and mine is only the viewer's" do
      path = send(path_method)
      log_in_as users(:no_expertise)
      api_put path, { value: "dislike" }
      log_in_as users(kind == "article" ? :ada : :guest)
      api_put path, { value: "like" }
      assert_equal({ "likes" => 1, "dislikes" => 1, "mine" => "like" }, response.parsed_body)
    end

    test "#{kind}: value must be the string like or dislike, and a bad value keeps the old vote" do
      log_in_as users(:no_expertise)
      path = send(path_method)
      api_put path, { value: "like" }
      [ {}, { value: "" }, { value: "love" }, { value: 1 }, { value: -1 }, { value: [ "like" ] }, { value: nil } ].each do |params|
        api_put path, params
        error = assert_validation_error "value", "is not included in the list"
        assert_equal "Value is not included in the list", error["message"]
      end
      delete path
      api_put path, { value: "LIKE" }
      assert_validation_error "value"
    end

    test "#{kind}: voting requires login" do
      api_put send(path_method), { value: "like" }
      assert_error :unauthorized, "unauthorized"
      delete send(path_method)
      assert_error :unauthorized, "unauthorized"
    end

    test "#{kind}: voting requires the CSRF token" do
      log_in_as users(:no_expertise)
      with_forgery_protection { api_put send(path_method), { value: "like" } }
      assert_error :forbidden, "invalid_csrf_token"
    end

    test "#{kind}: missing target returns 404" do
      log_in_as users(:no_expertise)
      api_put "/api/v1/#{kind}s/0/vote", { value: "like" }
      assert_error :not_found, "not_found"
      delete "/api/v1/#{kind}s/0/vote"
      assert_error :not_found, "not_found"
    end
  end

  test "users cannot vote on their own article or comment" do
    log_in_as users(:guest)
    assert_no_difference "ArticleVote.count" do
      api_put article_vote_path, { value: "like" }
    end
    error = assert_validation_error "value", "can't be on your own article"
    assert_equal "Value can't be on your own article", error["message"]

    log_in_as users(:ada)
    assert_no_difference "CommentVote.count" do
      api_put comment_vote_path, { value: "dislike" }
    end
    assert_validation_error "value", "can't be on your own comment"
  end

  test "PATCH is not routed" do
    log_in_as users(:no_expertise)
    patch article_vote_path, params: { value: "like" }.to_json, headers: { "CONTENT_TYPE" => "application/json" }
    assert_error :not_found, "not_found"
  end

  test "GET article, list and profile carry the votes object, with mine for the viewer" do
    ArticleVote.create!(article: rockets, user: users(:ada), choice: "like")
    ArticleVote.create!(article: rockets, user: users(:no_expertise), choice: "dislike")
    CommentVote.create!(comment: adas_comment, user: users(:guest), choice: "like")

    get "/api/v1/articles/#{rockets.id}"
    body = response.parsed_body
    assert_shape ApiTestHelper::ARTICLE_SHAPE, body
    assert_equal({ "likes" => 1, "dislikes" => 1, "mine" => nil }, body["votes"])
    assert_equal({ "likes" => 1, "dislikes" => 0, "mine" => nil }, body["comments"].find { |c| c["id"] == adas_comment.id }["votes"])
    assert_equal NO_VOTES, body["comments"].find { |c| c["id"] == comments(:second).id }["votes"]

    log_in_as users(:ada)
    get "/api/v1/articles"
    summary = response.parsed_body["articles"].find { |a| a["id"] == rockets.id }
    assert_equal({ "likes" => 1, "dislikes" => 1, "mine" => "like" }, summary["votes"])
    assert_equal NO_VOTES, response.parsed_body["articles"].find { |a| a["id"] == articles(:plain).id }["votes"]

    get "/api/v1/users/#{users(:guest).id}"
    assert_shape ApiTestHelper::USER_PROFILE_SHAPE, response.parsed_body
    assert_equal({ "likes" => 1, "dislikes" => 1, "mine" => "like" }, response.parsed_body["articles"].find { |a| a["id"] == rockets.id }["votes"])
  end

  test "new articles and comments start with no votes" do
    log_in_as users(:ada)
    api_post "/api/v1/articles", { title: "T", body: "B" }
    assert_equal NO_VOTES, response.parsed_body["votes"]
    api_post "/api/v1/articles/#{rockets.id}/comments", { body: "Hi" }
    assert_equal NO_VOTES, response.parsed_body["votes"]
  end

  test "vote counts do not add queries per article or comment" do
    log_in_as users(:ada)
    get "/api/v1/articles"
    baseline = count_queries { get "/api/v1/articles" }
    get "/api/v1/articles/#{rockets.id}"
    show_baseline = count_queries { get "/api/v1/articles/#{rockets.id}" }

    voters = 3.times.map { |i| User.create!(username: "voter#{i}", password: "password123") }
    3.times do |i|
      article = Article.create!(user: users(:guest), title: "Extra #{i}", body: "Body")
      comment = rockets.comments.create!(user: users(:guest), body: "Extra #{i}")
      voters.each do |voter|
        ArticleVote.create!(article:, user: voter, choice: "like")
        CommentVote.create!(comment:, user: voter, choice: "dislike")
      end
    end

    assert_equal baseline, count_queries { get "/api/v1/articles" }
    assert_equal show_baseline, count_queries { get "/api/v1/articles/#{rockets.id}" }
  end

  test "deleting an article, comment or user removes their votes" do
    ArticleVote.create!(article: rockets, user: users(:ada), choice: "like")
    CommentVote.create!(comment: adas_comment, user: users(:guest), choice: "like")
    CommentVote.create!(comment: comments(:on_plain), user: users(:no_expertise), choice: "like")

    assert_difference -> { ArticleVote.count } => -1, -> { CommentVote.count } => -1 do
      log_in_as users(:guest)
      delete "/api/v1/articles/#{rockets.id}"
    end
    assert_difference "CommentVote.count", -1 do
      users(:no_expertise).destroy!
    end
  end
end
