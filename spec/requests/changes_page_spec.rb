# frozen_string_literal: true

require "rails_helper"
require_relative "../workers/project_fixture"

RSpec.describe "Changes page", type: :request do
  include ProjectFixture
  include_context "basic_context"

  it "escapes the changed values" do
    project = full_project
    project.save!
    user.update!(program: project.project_anchor.program)
    Version.create!(
      item_type: "Project", item_id: project.id, event: "update", project: project, program: user.program,
      object_changes: { "name" => ["package", "<img src=x onerror=alert(1)>"] }
    )
    sign_in user

    get "/setup/projects/#{project.id}/changes"

    expect(response).to have_http_status(:ok)
    expect(response.body).to include('<ins class="differ">&lt;img src=x onerror=alert(1)&gt;</ins>')
    expect(response.body).not_to include("<img src=x")
  end
end
