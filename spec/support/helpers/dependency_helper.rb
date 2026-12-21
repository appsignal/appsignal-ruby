module DependencyHelper
  module_function

  def macos?
    RbConfig::CONFIG["host_os"].include?("darwin")
  end

  def ruby_version
    Gem::Version.new(RUBY_VERSION)
  end

  def ruby_3_1_or_newer?
    ruby_version >= Gem::Version.new("3.1.0")
  end

  def ruby_3_2_or_newer?
    ruby_version >= Gem::Version.new("3.2.0")
  end

  def ruby_3_4_or_newer?
    ruby_version >= Gem::Version.new("3.4.0")
  end

  def running_jruby?
    Appsignal::System.jruby?
  end

  def jruby_9_4_15_0?
    running_jruby? && JRUBY_VERSION == "9.4.15.0"
  end

  # Whether the optional OpenTelemetry gems collector mode needs are
  # installable in this bundle. They're no longer gemspec dependencies, so
  # the OTel specs only run under the `-collector` gemfiles (Ruby 3.1+). This
  # actually requires the gems (idempotent) so the guarded specs can use them.
  def opentelemetry_present?
    return @opentelemetry_present if defined?(@opentelemetry_present)

    @opentelemetry_present =
      begin
        require "opentelemetry/sdk"
        require "opentelemetry-metrics-sdk"
        require "opentelemetry-logs-sdk"
        true
      rescue LoadError
        false
      end
  end

  def rails_present?
    dependency_present? "rails"
  end

  def rails6_present?
    rails_present? && rails_version >= Gem::Version.new("6.0.0")
  end

  def rails6_1_present?
    rails_present? && rails_version >= Gem::Version.new("6.1.0")
  end

  def rails6_1_5_present?
    rails_present? && rails_version >= Gem::Version.new("6.1.5")
  end

  def rails7_present?
    rails_present? && rails_version >= Gem::Version.new("7.0.0")
  end

  def rails7_1_present?
    rails_present? && rails_version >= Gem::Version.new("7.1.0")
  end

  def rails8_1_present?
    rails_present? && rails_version >= Gem::Version.new("8.1.0")
  end

  def active_job_wraps_args?
    rails7_present? || (ruby_3_1_or_newer? && rails6_1_present? && !rails6_1_5_present?)
  end

  def rails_version
    Gem.loaded_specs["rails"].version
  end

  def sequel_present?
    dependency_present? "sequel"
  end

  def mongo_present?
    dependency_present? "mongo"
  end

  def resque_present?
    dependency_present? "resque"
  end

  def delayed_job_present?
    dependency_present? "delayed_job"
  end

  def redis_client_present?
    dependency_present? "redis-client"
  end

  def hiredis_client_present?
    dependency_present? "hiredis-client"
  end

  def redis_present?
    dependency_present? "redis"
  end

  def action_cable_present?
    dependency_present? "actioncable"
  end

  def action_mailer_present?
    dependency_present? "actionmailer"
  end

  def active_job_present?
    dependency_present? "activejob"
  end

  # Whether the Active Job adapter for Delayed Job can be loaded. Delayed Job
  # ships an adapter that subclasses `ActiveJob::QueueAdapters::AbstractAdapter`,
  # which Active Job only has from 7.2 on. Active Job ships an adapter of the
  # same name, so which of the two a `require` finds depends on the load order,
  # and the Delayed Job one raises below 7.2. Only drive the adapter on versions
  # where it loads whichever wins.
  def active_job_delayed_job_adapter_present?
    return false unless active_job_present? && delayed_job_present?

    Gem.loaded_specs["activejob"].version >= Gem::Version.new("7.2.0")
  end

  def active_support_present?
    dependency_present? "activesupport"
  end

  def sinatra_present?
    dependency_present? "sinatra"
  end

  def padrino_present?
    dependency_present? "padrino"
  end

  def grape_present?
    dependency_present? "grape"
  end

  def grape4_present?
    grape_present? && Gem.loaded_specs["grape"].version >= Gem::Version.new("4.0")
  end

  def webmachine_present?
    dependency_present? "webmachine"
  end

  def capistrano_present?
    dependency_present? "capistrano"
  end

  def capistrano2_present?
    capistrano_present? &&
      Gem.loaded_specs["capistrano"].version < Gem::Version.new("3.0")
  end

  def capistrano3_present?
    capistrano_present? &&
      Gem.loaded_specs["capistrano"].version >= Gem::Version.new("3.0")
  end

  def excon_present?
    dependency_present? "excon"
  end

  def faraday_present?
    dependency_present? "faraday"
  end

  def http_present?
    dependency_present? "http"
  end

  def http6_present?
    http_present? && Gem.loaded_specs["http"].version >= Gem::Version.new("6.0.0")
  end

  def que_present?
    dependency_present? "que"
  end

  def ownership_present?
    dependency_present?("ownership") &&
      Gem.loaded_specs["ownership"].version >= Gem::Version.new("0.2.0")
  end

  def code_ownership_present?
    dependency_present? "code_ownership"
  end

  def que1_present?
    que_present? &&
      Gem.loaded_specs["que"].version >= Gem::Version.new("1.0.0")
  end

  def que2_present?
    que_present? &&
      Gem.loaded_specs["que"].version >= Gem::Version.new("2.0.0")
  end

  def hanami_present?
    dependency_present? "hanami"
  end

  def hanami2_present?
    hanami_present? && Gem.loaded_specs["hanami"].version >= Gem::Version.new("2.0")
  end

  def hanami2_1_present?
    hanami_present? &&
      Gem::Version.new(::Hanami::VERSION) >= Gem::Version.new("2.1.0")
  end

  def hanami2_2_present?
    hanami_present? &&
      Gem::Version.new(::Hanami::VERSION) >= Gem::Version.new("2.2.0")
  end

  def hanami3_present?
    hanami_present? &&
      Gem::Version.new(::Hanami::VERSION) >= Gem::Version.new("3.0.0")
  end

  def dry_monitor_present?
    dependency_present? "dry-monitor"
  end

  def sidekiq_present?
    dependency_present?("sidekiq")
  end

  def shoryuken_present?
    dependency_present?("shoryuken")
  end

  def sidekiq8_present?
    sidekiq_present? &&
      Gem::Version.new(::Sidekiq::VERSION) >= Gem::Version.new("8.0.0")
  end

  def dependency_present?(dependency_file)
    Gem.loaded_specs.key? dependency_file
  end
end
