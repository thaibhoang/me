module ApplicationHelper
  NAV_ITEMS = [
    [ "Work", :projects_index_path ],
    [ "Writing", :blog_index_path ],
    [ "About", :about_path ],
    [ "Contact", :contact_path ]
  ].freeze

  def site_profile
    return @site_profile if defined?(@site_profile)

    @site_profile = Profile.includes(:social_links).first
  end

  def site_name
    site_profile&.full_name.presence || "Bùi Hoàng Thái"
  end

  def site_email
    site_profile&.email.presence || "hoangthai.ftu53@gmail.com"
  end

  def social_url(platform)
    site_profile&.social_links&.find { |link| link.platform.casecmp?(platform) }&.url
  end

  def nav_items
    NAV_ITEMS.map { |label, route| [ label, public_send(route) ] }
  end

  def nav_active?(path)
    return current_page?(path) if path == root_path

    request.path == path || request.path.start_with?("#{path}/")
  end

  def nav_link_classes(path)
    base = "rounded-full px-3 py-1.5 text-[15px] transition-colors focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-cobalt"
    if nav_active?(path)
      "#{base} bg-ink text-paper"
    else
      "#{base} text-ink-soft hover:bg-line/60 hover:text-ink"
    end
  end

  # Turns plain-text post content into HTML.
  # Blocks are separated by blank lines:
  #   "## Heading" or a short single line without end punctuation -> <h2>
  #   lines starting with "- "                                     -> <ul>
  #   ``` fenced blocks                                            -> <pre>
  #   anything else                                                -> <p>
  def format_post_body(text)
    html = +""
    text.to_s.gsub("\r\n", "\n").split(/^```[a-z]*\n(.*?)^```\s*$/m).each_with_index do |chunk, index|
      if index.odd?
        html << content_tag(:pre, content_tag(:code, chunk.rstrip))
        next
      end

      chunk.split(/\n{2,}/).map(&:strip).reject(&:blank?).each do |block|
        html << format_post_block(block)
      end
    end
    html.html_safe
  end

  private

  def format_post_block(block)
    lines = block.lines.map(&:strip)

    if block.start_with?("## ")
      content_tag(:h2, block.delete_prefix("## ").strip)
    elsif block.start_with?("### ")
      content_tag(:h3, block.delete_prefix("### ").strip)
    elsif lines.all? { |line| line.start_with?("- ") }
      content_tag(:ul, safe_join(lines.map { |line| content_tag(:li, line.delete_prefix("- ")) }))
    elsif lines.size == 1 && block.length <= 80 && block !~ /[.!?:,;"”)]\z/
      content_tag(:h2, block)
    else
      content_tag(:p, safe_join(lines, tag.br))
    end
  end
end
