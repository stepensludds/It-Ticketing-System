require "test_helper"

class WikisControllerTest < ActionDispatch::IntegrationTest
  setup do
    @admin = users(:admin)
    @agent = users(:agent)
    @end_user = users(:end_user)
    @admin_wiki = wikis(:admin_wiki)
    @agent_wiki = wikis(:agent_wiki)
  end

  test "admin can delete any wiki" do
    sign_in @admin
    assert_difference("Wiki.count", -1) do
      delete wiki_url(@agent_wiki)
    end
    assert_redirected_to wikis_path
    assert_equal "Wiki article was successfully deleted.", flash[:notice]
  end

  test "agent can delete their own wiki" do
    sign_in @agent
    assert_difference("Wiki.count", -1) do
      delete wiki_url(@agent_wiki)
    end
    assert_redirected_to wikis_path
    assert_equal "Wiki article was successfully deleted.", flash[:notice]
  end

  test "agent cannot delete another user's wiki" do
    sign_in @agent
    assert_no_difference("Wiki.count") do
      delete wiki_url(@admin_wiki)
    end
    assert_redirected_to wikis_path
    assert_equal "You are not authorized to delete this article.", flash[:alert]
  end

  test "end user cannot delete any wiki" do
    sign_in @end_user
    assert_no_difference("Wiki.count") do
      delete wiki_url(@agent_wiki)
    end
    assert_redirected_to wikis_path
    assert_equal "You are not authorized to delete this article.", flash[:alert]
  end
end
