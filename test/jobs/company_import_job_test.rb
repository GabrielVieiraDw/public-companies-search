require "test_helper"

class CompanyImportJobTest < ActiveJob::TestCase
  setup do
    Company.delete_all
  end

  test "imports companies asynchronously" do
    csv = <<~CSV
      coc_number;company_name;city
      321;Async Company;Rotterdam
    CSV

    assert_enqueued_with(job: CompanyImportJob) do
      CompanyImportJob.perform_later(
        import_token: "token",
        file_content: csv,
        filename: "companies.csv"
      )
    end

    perform_enqueued_jobs

    assert_equal 1, Company.count
    company = Company.find_by(coc_number: "321")
    assert_equal "Async Company", company.name
  end
end

