module Admin
  class ImportsController < BaseController
    before_action :require_super

    def new; end

    def template
      send_data "\uFEFF" + CatalogImport.template_csv, filename: "alaila-import-template.csv", type: "text/csv"
    end

    def create
      file = params[:file]
      return redirect_to(admin_import_path, alert: "اختر ملفاً") unless file.respond_to?(:tempfile)
      return redirect_to(admin_import_path, alert: "الحد الأقصى لحجم الملف 5 ميجابايت") if file.size > 5.megabytes
      @result = CatalogImport.new(file.tempfile.path, file.original_filename, current_store).call
      render :new
    rescue ArgumentError => e
      redirect_to admin_import_path, alert: e.message
    rescue StandardError => e
      Rails.logger.error("import failed: #{e.class} #{e.message}")
      redirect_to admin_import_path, alert: "تعذرت قراءة الملف. تأكد أنه Excel (.xlsx) أو CSV سليم."
    end
  end
end
