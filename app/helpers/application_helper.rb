module ApplicationHelper
  def flash_class(flash_type)
    mapping = {
      notice: "alert-success",
      alert: "alert-warning",
      error: "alert-danger"
    }

    "alert #{mapping[flash_type.to_sym] || 'alert-info'}"
  end
end
