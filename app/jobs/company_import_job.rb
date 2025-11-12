require "stringio"

class CompanyImportJob < ApplicationJob
  queue_as :default

  def perform(import_token:, file_content:, filename:)

    broadcast_status(import_token, :running, filename: filename)

    result = CompanyImporter.new(StringIO.new(file_content)).call

    broadcast_status(import_token, :finished, filename: filename, result: result)
  rescue StandardError => e
    Rails.logger.error("[CompanyImportJob] Failed: #{e.class} - #{e.message}")
    broadcast_status(import_token, :failed, filename: filename, error: e.message)
    raise
  end

  private

  def broadcast_status(import_token, status, filename:, result: nil, error: nil)
    Turbo::StreamsChannel.broadcast_replace_to(
      stream_name(import_token),
      target: dom_id(import_token),
      partial: "admin/companies/import_status",
      locals: {
        status: status,
        filename: filename,
        result: result,
        error: error
      }
    )
  end

  def stream_name(import_token)
    "company_import_#{import_token}"
  end

  def dom_id(import_token)
    "company-import-result-#{import_token}"
  end
end

