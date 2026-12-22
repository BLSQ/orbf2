# frozen_string_literal: true

require "rails_helper"

RSpec.describe Api::V2::ChangesController, type: :controller do
  include_context "basic_context"

  let(:program) { create :program }

  let(:project) do
    project = full_project
    project.project_anchor.update(token: "123456789", program: program)
    project.save!
    project
  end

  it "lists the changed fields, without the secrets" do
    Version.create!(
      item_type: "User", item_id: 0, event: "update", project: project, program: program,
      object_changes: {
        "email"                => ["before@test.com", "after@test.com"],
        "password"             => %w[old new],
        "encrypted_password"   => %w[old new],
        "reset_password_token" => [nil, "new"]
      }
    )

    request.headers["X-Token"] = "123456789"
    get :index

    expect(response).to have_http_status(:ok), response.body
    changes = JSON.parse(response.body)["data"]
    expect(changes.map { |change| change["attributes"]["diffs"] }).to eq(
      [[{ "field" => "email", "before" => "before@test.com", "after" => "after@test.com" }]]
    )
  end
end
