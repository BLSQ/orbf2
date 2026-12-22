# frozen_string_literal: true

# dhis2 uid of an org unit: a letter then 10 letters or digits
module OrgUnitId
  FORMAT = /\A[a-zA-Z][a-zA-Z0-9]{10}\z/

  def self.valid?(id)
    id.is_a?(String) && id.match?(FORMAT)
  end
end
