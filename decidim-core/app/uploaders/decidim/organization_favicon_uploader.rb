# frozen_string_literal: true

module Decidim
  # This class deals with uploading an organization's favicon.
  class OrganizationFaviconUploader < ImageUploader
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

    def variant(key)
      return model.send(mounted_as) if legacy_ico?

      super
    end

    def legacy_ico?
      attached? && (model.send(mounted_as).content_type == "image/vnd.microsoft.icon" ||
        model.send(mounted_as).filename.extension.to_s.downcase == "ico")
    end
  end
end
