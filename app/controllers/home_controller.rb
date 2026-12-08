class HomeController < ApplicationController
  def index
    @profile = Profile.first
    featured = Project.published.where(featured: true).ordered.includes(:tags, :project_achievements).to_a
    @lead_project = featured.first
    @featured_projects = featured.drop(1).first(3)
    @latest_posts = Post.published_recent.includes(:category).limit(3)
    set_page_meta(
      title: "Bùi Hoàng Thái | AI & Backend Engineer",
      description: "Software engineer in Hanoi building multi-agent AI systems and production backends with Python, Ruby on Rails and Go."
    )
    track_event("page_view", path: request.path)
  end

  def sitemap
    @posts = Post.published
    @projects = Project.published
    render layout: false
  end
end
