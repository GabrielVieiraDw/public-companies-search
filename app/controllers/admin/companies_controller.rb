module Admin
  class CompaniesController < ApplicationController
    def new
      @import_token = params[:import_token].presence || SecureRandom.uuid
    end

    def create
      import_token = params[:import_token].presence || SecureRandom.uuid

      if params[:file].blank?
        respond_to do |format|
          format.turbo_stream do
            render turbo_stream: turbo_stream.replace(
              "company-import-result-#{import_token}",
              partial: "admin/companies/import_status",
              locals: { status: :failed, filename: nil, result: nil, error: "Please choose a CSV file to import." }
            )
          end

          format.html do
            redirect_to new_admin_company_path(import_token: import_token),
                        alert: "Please choose a CSV file to import."
          end
        end
        return
      end

      file_content = params[:file].read
      filename = params[:file].original_filename

      CompanyImportJob.perform_later(
        import_token: import_token,
        file_content: file_content,
        filename: filename
      )

      respond_to do |format|
        format.turbo_stream do
          render turbo_stream: [
            turbo_stream.replace(
              "company-import-result-#{import_token}",
              partial: "admin/companies/import_status",
              locals: { status: :running, filename: filename, result: nil, error: nil }
            )
          ]
        end

        format.html do
          redirect_to new_admin_company_path(import_token: import_token),
                      notice: "Import started for #{filename}. Results will appear shortly."
        end
      end
    end
  end
end

