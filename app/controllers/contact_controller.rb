class ContactController < ApplicationController
  def new
    @contact_message = ContactMessage.new
    load_contact_page
    track_event("page_view", path: request.path)
  end

  def create
    @contact_message = ContactMessage.new(contact_message_params.merge(source_page: request.referer))
    if @contact_message.save
      track_event("contact_submit", source_page: @contact_message.source_page)
      redirect_to contact_path, notice: "Thanks, your message was sent. I usually reply within a day or two."
    else
      load_contact_page
      render :new, status: :unprocessable_entity
    end
  end

  private

  def load_contact_page
    @social_links = Profile.first&.social_links&.order(:position)
    set_page_meta(
      title: "Contact | Bùi Hoàng Thái",
      description: "Get in touch about AI engineer or backend roles, freelance work, or a project you want to talk through."
    )
  end

  def contact_message_params
    params.require(:contact_message).permit(:name, :email, :subject, :message)
  end
end
