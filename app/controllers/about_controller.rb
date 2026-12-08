class AboutController < ApplicationController
  def show
    @profile = Profile.includes(:experiences, :skills, :social_links).first
    @timeline = Project.published.where.not(started_on: nil).where.not(client_kind: "Side project").order(started_on: :desc)
    set_page_meta(
      title: "About | Bùi Hoàng Thái",
      description: "Background, experience and skills of Bùi Hoàng Thái, AI and backend engineer at Amcolab in Hanoi."
    )
    track_event("page_view", path: request.path)
  end
end
