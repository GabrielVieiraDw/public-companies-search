require "test_helper"

class CompanyTest < ActiveSupport::TestCase
  def setup
    Company.delete_all
  end

  test "validates presence of core attributes" do
    company = Company.new
    assert_not company.valid?
    assert_equal ["can't be blank"], company.errors[:coc_number]
    assert_equal ["can't be blank"], company.errors[:name]
    assert_equal ["can't be blank"], company.errors[:city]
  end

  test "enforces uniqueness of coc_number" do
    Company.create!(coc_number: "123", name: "First", city: "Rotterdam")
    duplicate = Company.new(coc_number: "123", name: "Second", city: "Amsterdam")

    assert_not duplicate.valid?
    assert_equal ["has already been taken"], duplicate.errors[:coc_number]
  end

  test "search finds results by partial name, city, or number" do
    Company.create!(coc_number: "12345", name: "Beequip BV", city: "Rotterdam")
    Company.create!(coc_number: "67890", name: "Other Corp", city: "Amsterdam")

    assert_equal 1, Company.search("Bee").count
    assert_equal 1, Company.search("dam").count
    assert_equal 1, Company.search("123").count
    assert_empty Company.search("")
  end
end

