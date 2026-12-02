require "test_helper"

class WwwRedirectTest < ActionDispatch::IntegrationTest
  test "www redirects to the apex domain, keeping path and query" do
    host! "www.eli5ience.com"
    get "/articles/1?x=1"
    assert_redirected_to "https://eli5ience.com/articles/1?x=1"
    assert_response :moved_permanently
  end

  test "non-GET requests on www are redirected too" do
    host! "www.eli5ience.com"
    post "/session"
    assert_redirected_to "https://eli5ience.com/session"
  end

  test "the apex domain is not redirected" do
    host! "eli5ience.com"
    get "/up"
    assert_response :success
  end
end
