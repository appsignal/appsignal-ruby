# frozen_string_literal: true

require "set"

module Appsignal
  module Metrics
    # @!visibility private
    module Name
      PATTERN = /\A[a-z][a-z0-9._]{0,239}\z/.freeze
      DOCS_URL = "https://docs.appsignal.com/metrics/custom.html#metric-naming"
      WARNED = Set.new
      MUTEX = Mutex.new

      class << self
        def convert(name)
          string = to_string(name)
          unless string
            warn_once(
              "The metric name #{inspect_name(name)} is not a string, " \
                "so AppSignal drops its values."
            )
            return
          end

          string = Appsignal::Utils::UTF8.encode(string)
          unless PATTERN.match?(string)
            warn_once(
              "The metric name #{string.inspect} does not follow AppSignal's " \
                "metric naming rules, and may not be stored. Metric names are " \
                "up to 240 lowercase letters, digits, dots and underscores, " \
                "starting with a letter. See #{DOCS_URL}"
            )
          end
          string
        end

        private

        def to_string(name)
          return if name.nil?

          string = name.is_a?(String) ? name : name.to_s
          string if string.is_a?(String)
        rescue NoMethodError
          nil
        end

        def inspect_name(name)
          name.inspect
        rescue NoMethodError
          Kernel.instance_method(:inspect).bind_call(name)
        end

        def warn_once(message)
          return unless MUTEX.synchronize { WARNED.add?(message) }

          Appsignal.internal_logger.warn(message)
        end
      end
    end
  end
end
