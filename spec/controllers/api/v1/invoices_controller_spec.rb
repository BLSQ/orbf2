# frozen_string_literal: true

require "rails_helper"

RSpec.describe Api::V1::InvoicesController, type: :controller do
  describe "When post create" do
    let(:program) { create :program }
    let(:project_anchor) { create :project_anchor, token: token, program: program }
    let(:token) { "123456789" }
    let(:orgunitid) { "vRC0stJ5y9Q" }
    let(:period) { "201612" }

    it "should schedule invoice for a given period, ou" do
      post :create, params: {
        pe:    period,
        token: project_anchor.token,
        ou:    orgunitid
      }
      expect(response.body).to eq({ project_anchor: 1 }.to_json)
      expect(InvoiceForProjectAnchorWorker).to have_enqueued_sidekiq_job(
        project_anchor.id, 2016, 4, [orgunitid]
      )

      expect(job_attributes).to eq("dhis2_period"      => "2016Q4",
                                   "orgunit_ref"       => orgunitid,
                                   "project_anchor_id" => project_anchor.id,
                                   "status"            => "enqueued")
    end

    it "handle double schedule invoice for a given period, ou" do
      post :create, params: { pe: "201612", token: project_anchor.token, ou: orgunitid }
      before_job_attributes = job_attributes
      post :create, params: { pe: "201612", token: project_anchor.token, ou: orgunitid }
      expect(job_attributes).to eq(before_job_attributes)
    end

    it "refuses an invalid org unit id" do
      ["", "orgunitid", "vRC0stJ5y9Q1", "vRC0stJ5y9 ", "vRC0stJ5y9Q\n", nil].each do |invalid_id|
        post :create, params: { pe: period, token: project_anchor.token, ou: invalid_id }

        expect(response).to have_http_status(:bad_request), "#{invalid_id.inspect} should be refused"
        expect(JSON.parse(response.body)).to eq("status" => "KO", "message" => "invalid org unit id")
      end
      expect(InvoiceForProjectAnchorWorker.jobs).to be_empty
      expect(project_anchor.invoicing_jobs).to be_empty
    end

    def job_attributes
      project_anchor.reload
      project_anchor.invoicing_jobs
                    .last
                    .attributes
                    .slice("project_anchor_id",
                           "orgunit_ref",
                           "orgunitid",
                           "dhis2_period",
                           "status")
    end
  end
end
