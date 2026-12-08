class BlogController < ApplicationController
  def index
    @categories = Category.joins(:posts).where(posts: { status: :published }).distinct.order(:name)
    @tags = Tag.joins(:posts).where(posts: { status: :published }).distinct.order(:name)
    @posts = Post.published_recent.includes(:category, :tags)
    @posts = @posts.where(category: Category.find_by(slug: params[:category])) if params[:category].present?
    @posts = @posts.joins(:tags).where(tags: { slug: params[:tag] }).distinct if params[:tag].present?

    set_page_meta(
      title: "Writing | Bùi Hoàng Thái",
      description: "Notes from building AI agents, Rails and Go backends, and the infrastructure behind them."
    )
    track_event("page_view", path: request.path, category: params[:category], tag: params[:tag])
  end

  def show
    @post = Post.published.includes(:category, :tags).find_by!(slug: params[:slug])
    @more_posts = Post.published_recent.where.not(id: @post.id).limit(3)
    set_page_meta(
      title: "#{@post.meta_title.presence || @post.title} | Bùi Hoàng Thái",
      description: @post.meta_description.presence || @post.excerpt,
      type: "article"
    )
    track_event("page_view", path: request.path, post_slug: @post.slug)
  end
end
