# This API-only app has no asset pipeline, but the Heroku Ruby buildpack still
# runs `assets:precompile` during the build when the task exists. We use that
# hook to precompile the bootsnap cache (Ruby bytecode + YAML) into the slug,
# so a dyno waking from sleep doesn't have to compile every file on first boot.
namespace :assets do
  desc "Precompile the bootsnap cache for gems, app/, lib/ and config/"
  task :precompile do
    sh "bundle exec bootsnap precompile --gemfile app/ lib/ config/"
  end
end
