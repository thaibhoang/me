require "test_helper"

class SeedsTest < ActionDispatch::IntegrationTest
  test "seeds load twice without duplicating content and every page renders" do
    silence_stream($stdout) { 2.times { Rails.application.load_seed } }

    assert_equal 1, Profile.count
    assert_equal 9, Project.published.count
    assert_equal 8, Post.published.count
    assert_equal 1, Experience.count
    assert_equal 3, SocialLink.count
    assert_equal 0, ProjectVisual.where("image_url LIKE ?", "%picsum%").count

    [ root_path, projects_index_path, blog_index_path, about_path, contact_path ].each do |path|
      get path
      assert_response :success, "#{path} should render"
    end

    Project.published.find_each do |project|
      get project_path(project.slug)
      assert_response :success, "project #{project.slug} should render"
    end

    Post.published.find_each do |post|
      get blog_post_path(post.slug)
      assert_response :success, "post #{post.slug} should render"
    end
  end

  private

  def silence_stream(stream)
    original = stream.dup
    stream.reopen(File::NULL)
    yield
  ensure
    stream.reopen(original)
  end
end
