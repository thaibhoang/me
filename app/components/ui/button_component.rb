module Ui
  class ButtonComponent < ViewComponent::Base
    STYLES = {
      primary: "inline-flex items-center justify-center gap-2 rounded-full bg-ink px-5 py-2.5 text-[15px] font-semibold text-paper transition-colors hover:bg-cobalt-deep",
      secondary: "inline-flex items-center justify-center gap-2 rounded-full border border-ink/20 bg-panel px-5 py-2.5 text-[15px] font-semibold text-ink transition-colors hover:border-ink",
      chip: "inline-flex items-center rounded-full border border-line bg-panel px-3 py-1 text-[13px] text-ink-soft transition-colors hover:border-ink-faint hover:text-ink",
      chip_active: "inline-flex items-center rounded-full border border-cobalt/30 bg-cobalt/[0.07] px-3 py-1 text-[13px] font-medium text-cobalt-deep transition-colors hover:border-cobalt"
    }.freeze

    def initialize(label:, href: nil, variant: :primary, type: :button, classes: nil, html_options: {})
      @label = label
      @href = href
      @variant = variant.to_sym
      @type = type
      @classes = classes
      @html_options = html_options
    end

    attr_reader :label, :href, :type, :html_options

    def link?
      href.present?
    end

    def button_classes
      [ STYLES.fetch(@variant, STYLES[:primary]), @classes ].compact.join(" ")
    end
  end
end
