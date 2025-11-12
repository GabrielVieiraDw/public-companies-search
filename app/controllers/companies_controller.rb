class CompaniesController < ApplicationController
  def index
    @query = params[:query].to_s.strip
    @companies = @query.present? ? Company.search(@query) : Company.none

    respond_to do |format|
      format.html
      format.turbo_stream do
        expires_now
        response.headers["Cache-Control"] = "no-store, max-age=0, must-revalidate"
        response.headers["Pragma"] = "no-cache"
        response.headers.delete("ETag")

        render turbo_stream: turbo_stream.update(
          "companies-results",
          partial: "companies/results",
          locals: { companies: @companies, query: @query }
        )
      end
    end
  end
end

