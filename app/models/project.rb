class Project < ApplicationRecord
  has_many :project_links, dependent: :destroy
  has_many :project_visuals, dependent: :destroy
  has_many :project_metrics, dependent: :destroy
  has_many :project_achievements, dependent: :destroy
  has_many :project_tags, dependent: :destroy
  has_many :tags, through: :project_tags

  enum :status, { draft: 0, published: 1 }

  validates :title, :slug, :summary, presence: true
  validates :slug, uniqueness: true

  scope :latest, -> { order(published_at: :desc, created_at: :desc) }
  scope :published_recent, -> { published.latest }
  # Portfolio order: explicit position first, then most recent work.
  scope :ordered, -> { order(position: :asc, started_on: :desc, published_at: :desc) }

  def ongoing?
    started_on.present? && ended_on.nil?
  end

  def period_label
    return if started_on.blank?

    finish = ended_on ? ended_on.strftime("%b %Y") : "Present"
    "#{started_on.strftime('%b %Y')} – #{finish}"
  end

  def start_year
    started_on&.year
  end

  # Title without the "Name — tagline" suffix used in seeds.
  def short_title
    title.to_s.split(" — ").first
  end

  def tagline
    parts = title.to_s.split(" — ", 2)
    parts.size == 2 ? parts.last : nil
  end
end
