source 'https://rubygems.org'
git_source(:github) { |repo| "https://github.com/#{repo}.git" }

ruby '3.3.14'

gem 'rails', '~> 7.1.0'
gem 'pg', '~> 1.5'
# Use Puma as the app server
gem 'puma', '~> 6.4'
# Use ActiveModel has_secure_password
gem 'bcrypt', '~> 3.1.7'
gem 'active_model_serializers', '~> 0.10.14'
gem 'carrierwave', '~> 2.2'
gem 'carrierwave-base64', '~> 2.11'
gem 'cloudinary'
gem 'jwt'
# Rails 7.1's JSON encoder passes quirks_mode, which json 3 removed.
gem 'json', '~> 2.10'

# Reduces boot times through caching; required in config/boot.rb
gem 'bootsnap', require: false

# Use Rack CORS for handling Cross-Origin Resource Sharing (CORS), making cross-origin AJAX possible
gem 'rack-cors'

group :development, :test do
  # Heroku supplies config vars, so .env loading is only needed locally.
  gem 'dotenv-rails'
  gem 'debug', platforms: %i[mri windows]
end

# Windows does not include zoneinfo files, so bundle the tzinfo-data gem
gem 'tzinfo-data', platforms: %i[windows jruby]
