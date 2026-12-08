class Post < ApplicationRecord
  WORDS_PER_MINUTE = 220

  belongs_to :category, optional: true
  has_many :post_tags, dependent: :destroy
  has_many :tags, through: :post_tags

  enum :status, { draft: 0, published: 1 }

  validates :title, :slug, :excerpt, :content, presence: true
  validates :slug, uniqueness: true

  scope :latest, -> { order(published_at: :desc, created_at: :desc) }
  scope :published_recent, -> { published.latest }

  def published_on
    (published_at || created_at)&.to_date
  end

  def reading_minutes
    [ (content.to_s.split.size / WORDS_PER_MINUTE.to_f).ceil, 1 ].max
  end
end
