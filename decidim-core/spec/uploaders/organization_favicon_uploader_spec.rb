# frozen_string_literal: true

require "spec_helper"

module Decidim
  describe OrganizationFaviconUploader do
    subject { uploader }

    let(:uploader) { described_class.new(model, mounted_as) }
    let(:model) { create(:organization) }
    let(:mounted_as) { :favicon }

    describe "#extension_allowlist" do
      subject { uploader.extension_allowlist }

      it "returns the custom allowed extensions" do
        expect(subject).to eq(%w(png jpg jpeg webp))
      end
    end

    describe "#content_type_allowlist" do
      subject { uploader.content_type_allowlist }

      it "returns the correct MIME types" do
        expect(subject).to eq(%w(image/png image/jpeg image/webp))
      end
    end

    describe "legacy ICO favicons" do
      let(:model) { create(:organization, favicon: nil) }
      let(:content_type) { "image/vnd.microsoft.icon" }
      let(:filename) { "icon.ico" }

      before do
        blob = ActiveStorage::Blob.create_and_upload!(
          io: File.open(Decidim::Dev.asset("icon.ico")),
          filename:,
          content_type:,
          identify: false
        )
        ActiveStorage::Attachment.create!(name: "favicon", record: model, blob:)
        model.reload
      end

      it "serves the original without generating a variant" do
        expect(uploader.variant(:small)).to eq(model.favicon)
        expect(uploader.variant(:favicon)).to eq(model.favicon)
      end

      context "when the content type differs" do
        let(:content_type) { "application/octet-stream" }

        it "recognizes the filename extension" do
          expect(uploader.variant(:medium)).to eq(model.favicon)
        end
      end
    end
  end
end
