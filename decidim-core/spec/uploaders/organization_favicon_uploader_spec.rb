# frozen_string_literal: true

require "spec_helper"

module Decidim
  describe OrganizationFaviconUploader do
    subject { uploader }

    let(:uploader) { described_class.new(model, mounted_as) }
    let(:model) { create(:organization) }
    let(:mounted_as) { :favicon }

    shared_context "with a stored ICO favicon" do
      let(:model) { create(:organization, favicon: nil) }

      before do
        blob = ActiveStorage::Blob.create_and_upload!(
          io: File.open(Decidim::Dev.asset("icon.ico")),
          filename: "icon.ico",
          content_type: "image/vnd.microsoft.icon",
          identify: false
        )
        ActiveStorage::Attachment.create!(name: "favicon", record: model, blob:)
        model.reload
      end
    end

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

      context "when the organization already has an ICO favicon" do
        include_context "with a stored ICO favicon"

        it "allows the stored favicon" do
          expect(subject).to eq(%w(image/png image/jpeg image/webp image/vnd.microsoft.icon))
        end
      end
    end

    describe "organization validation" do
      let(:ico) { Decidim::Dev.test_file("icon.ico", "image/vnd.microsoft.icon") }

      it "does not allow uploading an ICO favicon" do
        model.favicon = ico

        expect(model).not_to be_valid
        expect(model.errors[:favicon]).not_to be_empty
      end

      context "when the organization already has an ICO favicon" do
        include_context "with a stored ICO favicon"

        it "can be updated" do
          expect(model.update(reference_prefix: "NEW")).to be(true)
          expect(model.reload.favicon.filename.to_s).to eq("icon.ico")
        end

        it "can be updated when the same favicon is submitted again" do
          expect(model.update(favicon: model.favicon.blob.signed_id, reference_prefix: "NEW")).to be(true)
          expect(model.reload.favicon.filename.to_s).to eq("icon.ico")
        end

        it "does not allow uploading another ICO favicon" do
          model.favicon = ico

          expect(model).not_to be_valid
          expect(model.errors[:favicon]).not_to be_empty
        end

        it "can be replaced with a supported format" do
          model.favicon = Decidim::Dev.test_file("icon.png", "image/png")

          expect(model.save).to be(true)
          expect(model.reload.favicon.content_type).to eq("image/png")
        end
      end
    end
  end
end
