class ProjectsController < ApplicationController
  def index
    @tags = Tag.joins(:projects).where(projects: { status: :published }).distinct.order(:name)
    @projects = Project.published.ordered.includes(:tags)
    @projects = @projects.joins(:tags).where(tags: { slug: params[:tag] }).distinct if params[:tag].present?
    set_page_meta(
      title: "Work | Bùi Hoàng Thái",
      description: "Case studies: AI agent platforms, AI factories, Rails and Go backends, real-time systems and the infrastructure behind them."
    )
    track_event("page_view", path: request.path, tag: params[:tag])
  end

  def show
    @project = Project.published.includes(:project_links, :project_visuals, :project_metrics, :project_achievements, :tags).find_by!(slug: params[:slug])
    ordered_ids = Project.published.ordered.pluck(:id)
    next_id = ordered_ids[(ordered_ids.index(@project.id).to_i + 1) % ordered_ids.size]
    @next_project = Project.find_by(id: next_id) unless next_id == @project.id
    set_page_meta(
      title: "#{@project.meta_title.presence || @project.title} | Bùi Hoàng Thái",
      description: @project.meta_description.presence || @project.summary
    )
    track_event("page_view", path: request.path, project_slug: @project.slug)
  end
end
