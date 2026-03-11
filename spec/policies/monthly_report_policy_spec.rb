require "rails_helper"

RSpec.describe MonthlyReportPolicy do
  describe "#create?" do
    it "allows owner" do
      user = create(:user)
      report = build(:monthly_report, user: user)

      expect(described_class.new(user, report).create?).to be(true)
    end

    it "allows manager for other user's report" do
      manager = create(:user, :project_manager)
      other_user = create(:user)
      report = build(:monthly_report, user: other_user)

      expect(described_class.new(manager, report).create?).to be(true)
    end

    it "allows team lead for own developer report" do
      lead = create(:user, :team_lead)
      developer = create(:user, team_lead: lead)
      report = build(:monthly_report, user: developer)

      expect(described_class.new(lead, report).create?).to be(true)
    end

    it "disallows unrelated developer" do
      user = create(:user)
      other_user = create(:user)
      report = build(:monthly_report, user: other_user)

      expect(described_class.new(user, report).create?).to be(false)
    end
  end

  describe "#destroy?" do
    it "allows owner" do
      user = create(:user)
      report = build(:monthly_report, user: user)

      expect(described_class.new(user, report).destroy?).to be(true)
    end

    it "allows manager for other user's report" do
      manager = create(:user, :project_manager)
      other_user = create(:user)
      report = build(:monthly_report, user: other_user)

      expect(described_class.new(manager, report).destroy?).to be(true)
    end

    it "disallows unrelated developer" do
      user = create(:user)
      other_user = create(:user)
      report = build(:monthly_report, user: other_user)

      expect(described_class.new(user, report).destroy?).to be(false)
    end
  end

  describe "scope" do
    it "returns own and team reports for team lead" do
      lead = create(:user, :team_lead)
      team_member = create(:user, team_lead: lead)
      outsider = create(:user)

      own_report = create(:monthly_report, user: lead)
      team_report = create(:monthly_report, user: team_member, month: ((Date.current.month % 12) + 1), year: Date.current.year)
      outside_report = create(:monthly_report, user: outsider, month: ((Date.current.month % 12) + 2), year: Date.current.year)

      resolved = described_class::Scope.new(lead, MonthlyReport).resolve

      expect(resolved).to include(own_report, team_report)
      expect(resolved).not_to include(outside_report)
    end
  end
end
