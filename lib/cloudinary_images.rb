require "cloudinary" # reads CLOUDINARY_URL

# Helpers for pulling existing image assets out of Cloudinary (used by seeds and rake tasks).
module CloudinaryImages
  module_function

  # All image resources matching an optional public_id prefix (e.g. "samples"), following pagination.
  def search(prefix = nil)
    expression = "resource_type:image"
    expression += " AND public_id:#{prefix}/*" if prefix.present?

    resources = []
    cursor = nil
    loop do
      query = Cloudinary::Search.expression(expression).sort_by("created_at", "desc").max_results(100)
      query = query.next_cursor(cursor) if cursor
      result = query.execute
      resources.concat(result["resources"])
      cursor = result["next_cursor"]
      break unless cursor
    end
    resources
  end

  # The value CarrierWave's Cloudinary integration stores in a mounted column.
  def identifier(asset)
    "image/upload/v#{asset['version']}/#{asset['public_id']}.#{asset['format']}"
  end
end
