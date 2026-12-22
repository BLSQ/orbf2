# frozen_string_literal: true

require "rails_helper"
require "data_test"

RSpec.describe "Data test artefacts zip" do
  let(:directory) { Pathname.new(Dir.mktmpdir) }
  let(:bucket_file) { directory.join("in_s3.zip").to_s }
  let(:output_directory) { directory.join("artefacts").tap(&:mkdir) }

  before do
    stub_const("DataTest::S3_REGION", "eu-central-1")
    allow_any_instance_of(DataTest::Uploader).to receive(:store) { |_, path, **| FileUtils.cp(path, bucket_file) }
    allow_any_instance_of(DataTest::Fetcher).to receive(:get) { |_, _name, path| FileUtils.cp(bucket_file, path) }
  end

  after { FileUtils.remove_entry(directory) }

  it "extracts the uploaded files in the artefacts directory, replacing the existing ones" do
    directory.join("project.yml").write("new project")
    directory.join("result.json").write("{}")
    output_directory.join("project.yml").write("old project")

    DataTest::Uploader.new.store_zip([directory.join("project.yml").to_s, directory.join("result.json").to_s])
    DataTest::Fetcher.new.get_and_extract_zip(output_directory)

    extracted = output_directory.children.to_h { |file| [file.basename.to_s, file.read] }
    expect(extracted).to eq("project.yml" => "new project", "result.json" => "{}")
  end
end
