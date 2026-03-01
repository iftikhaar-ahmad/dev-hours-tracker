module Reports
  class GenerateMonthlyReport
    def self.call(user:, month:, year:)
      new(user:, month:, year:).call
    end

    def initialize(user:, month:, year:)
      @user = user
      @month = month
      @year = year
    end

    def call
      report = MonthlyReport.find_or_initialize_by(user:, month:, year:)
      report.total_hours = time_entries.sum(:hours)
      report.status = :draft
      report.save!
      report
    end

    private

    attr_reader :user, :month, :year

    def time_entries
      user.time_entries.for_month(year, month)
    end
  end
end
