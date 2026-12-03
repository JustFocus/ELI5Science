# Accepts only absolute http(s) URLs with a host. Blank values are skipped
# (nil means "no link"). With allow_path, a path on this site ("/images/a.png",
# not the protocol-relative "//host/a.png") is accepted too.
#
#   validates :image_link, http_url: { maximum: 2048, allow_path: true }
class HttpUrlValidator < ActiveModel::EachValidator
  SCHEMES = %w[http https].freeze

  def validate_each(record, attribute, value)
    return if value.blank?

    max = options[:maximum]
    if max && value.length > max
      record.errors.add(attribute, :too_long, count: max)
    elsif !acceptable?(value)
      record.errors.add(attribute, options[:message] || "must be an http or https URL")
    end
  end

  private

  def acceptable?(value)
    uri = URI.parse(value)
    if uri.scheme.nil?
      options[:allow_path] && uri.host.nil? && value.start_with?("/")
    else
      SCHEMES.include?(uri.scheme.downcase) && uri.host.present?
    end
  rescue URI::InvalidURIError
    false
  end
end
