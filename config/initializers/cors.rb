# Be sure to restart your server when you modify this file.

# Avoid CORS issues when API is called from the frontend app.
# Handle Cross-Origin Resource Sharing (CORS) in order to accept cross-origin AJAX requests.

# Read more: https://github.com/cyu/rack-cors

Rails.application.config.middleware.insert_before 0, Rack::Cors do
  allow do

    # FRONTEND_ORIGIN is a comma-separated list of allowed origins, e.g.
    # "https://spinoff-front-1234.herokuapp.com". Any origin is allowed in development.
    if Rails.env.development? || Rails.env.test?
      origins '*'
    else
      origins(*ENV.fetch('FRONTEND_ORIGIN', '').split(',').map(&:strip).reject(&:empty?))
    end
    resource '*',
      headers: :any,
      methods: [:get, :post, :put, :patch, :delete, :options, :head]
  end
end
