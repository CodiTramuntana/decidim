# frozen_string_literal: true

module Decidim
  # This class deals with uploading an organization's favicon.
  class OrganizationFaviconUploader < ImageUploader
    ICO_CONTENT_TYPE = "image/vnd.microsoft.icon"

    SIZES = {
      huge: 512,
      big: 192,
      medium: 180,
      small: 32,
      favicon: 256
    }.freeze

    set_variants do
      SIZES.transform_values do |value|
        {
          resize_and_pad: [value, value],
          format: :png
        }
      end
    end

    def extension_allowlist
      %w(png jpg jpeg webp)
    end

    # ICO favicons cannot be uploaded anymore, but the organizations that already
    # have one need to remain valid. Otherwise, they could not be updated.
    def content_type_allowlist
      return super unless stored_ico?

      super + [ICO_CONTENT_TYPE]
    end

    private

    # The forms submit the current favicon again when it is not changed, so check
    # that the file is the stored one instead of checking for pending changes.
    def stored_ico?
      stored_blob = model.public_send("#{mounted_as}_blob")
      return false unless stored_blob&.content_type == ICO_CONTENT_TYPE

      model.public_send(mounted_as).blob == stored_blob
    end
  end
end
