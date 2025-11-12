class Company < ApplicationRecord
  validates :coc_number, presence: true, uniqueness: true
  validates :name, :city, presence: true

  scope :ordered_by_name, -> { order(name: :asc) }

  def self.search(query)
    return none if query.blank?

    sanitized_query = ActiveRecord::Base.sanitize_sql_like(query.to_s)
    normalized_query = sanitized_query.downcase
    pattern = "%#{normalized_query}%"
    numeric_pattern = "%#{sanitized_query}%"

    where(
      arel_table[:name].lower.matches(pattern)
        .or(arel_table[:city].lower.matches(pattern))
        .or(arel_table[:coc_number].matches(numeric_pattern))
    ).ordered_by_name.limit(25)
  end
end

