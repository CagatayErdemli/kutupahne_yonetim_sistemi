WickedPdf.config = {
  exe_path: '/usr/local/bin/wkhtmltopdf'
}

# Ubuntu için otomatik path bulma
if Rails.env.development? || Rails.env.test?
  WickedPdf.config = {
    exe_path: `which wkhtmltopdf`.strip.presence || '/usr/bin/wkhtmltopdf'
  }
end