require "csv"

class CompanyImporter
  Result = Struct.new(:imported, :skipped, :errors, keyword_init: true)

  def initialize(io)
    @io = io
  end

  def call
    Result.new(imported: 0, skipped: 0, errors: []).tap do |result|
      each_row.with_index(2) do |row, line_number|
        import_row(row, result, line_number)
      end
    rescue CSV::MalformedCSVError => e
      result.errors << { line: nil, message: "Invalid CSV format: #{e.message}" }
    end
  end

  private

  attr_reader :io

  def each_row
    csv_text = io.respond_to?(:read) ? io.read : io.to_s
    csv = CSV.new(csv_text, headers: true, col_sep: ";")
    csv.each
  ensure
    io.rewind if io.respond_to?(:rewind)
  end

  def import_row(row, result, line_number)
    attributes = extract_attributes(row)
    if attributes[:coc_number].blank?
      result.skipped += 1
      result.errors << { line: line_number, message: "Missing CoC number" }
      return
    end

    company = Company.find_or_initialize_by(coc_number: attributes[:coc_number])
    company.assign_attributes(attributes)

    if company.save
      result.imported += 1
    else
      result.skipped += 1
      result.errors << { line: line_number, message: company.errors.full_messages.to_sentence }
    end
  end

  def extract_attributes(row)
    {
      coc_number: row["coc_number"]&.strip,
      name: row["company_name"]&.strip,
      city: row["city"]&.strip
    }
  end
end

