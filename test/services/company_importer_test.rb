require "test_helper"

class CompanyImporterTest < ActiveSupport::TestCase
  def setup
    Company.delete_all
  end

  test "imports companies and keeps last occurrence for duplicates" do
    csv = <<~CSV
      coc_number;company_name;city
      123;First Company;Rotterdam
      456;Second Company;Amsterdam
      123;Updated Company;The Hague
    CSV

    result = CompanyImporter.new(StringIO.new(csv)).call

    assert_equal 2, result.imported
    assert_equal 0, result.skipped
    assert_equal 0, result.errors.size

    assert_equal 2, Company.count
    company = Company.find_by(coc_number: "123")
    assert_equal "Updated Company", company.name
    assert_equal "The Hague", company.city
  end

  test "records errors for rows without coc number" do
    csv = <<~CSV
      coc_number;company_name;city
      ;No CoC;Somewhere
    CSV

    result = CompanyImporter.new(StringIO.new(csv)).call

    assert_equal 0, result.imported
    assert_equal 1, result.skipped
    assert_equal 1, result.errors.size
    assert_match(/Missing CoC number/, result.errors.first[:message])
  end
end

