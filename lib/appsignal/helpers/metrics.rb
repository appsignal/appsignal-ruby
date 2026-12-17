# frozen_string_literal: true

require "appsignal/metrics/name"

module Appsignal
  module Helpers
    module Metrics
      # Report a gauge metric.
      #
      # @since 2.6.0
      # @param name [String, Symbol] The name of the metric.
      # @param value [Integer, Float] The value of the metric.
      # @param tags [Hash<String, Object>] The tags for the metric. The Hash
      #   keys can be either a String or a Symbol. The tag values can be a
      #   String, Symbol, Integer, Float, TrueClass or FalseClass.
      # @return [void]
      #
      # @see https://docs.appsignal.com/metrics/custom.html
      #   Metrics documentation
      def set_gauge(name, value, tags = {})
        name = Appsignal::Metrics::Name.convert(name)
        return unless name

        Appsignal::Backends.metrics.set_gauge(
          name,
          value,
          Appsignal::Utils::UTF8.encode_hash(tags)
        )
      end

      # Report a counter metric.
      #
      # @since 2.6.0
      # @param name [String, Symbol] The name of the metric.
      # @param value [Integer, Float] The value of the metric.
      # @param tags [Hash<String, Object>] The tags for the metric. The Hash
      #   keys can be either a String or a Symbol. The tag values can be a
      #   String, Symbol, Integer, Float, TrueClass or FalseClass.
      # @return [void]
      #
      # @see https://docs.appsignal.com/metrics/custom.html
      #   Metrics documentation
      def increment_counter(name, value = 1.0, tags = {})
        name = Appsignal::Metrics::Name.convert(name)
        return unless name

        Appsignal::Backends.metrics.increment_counter(
          name,
          value,
          Appsignal::Utils::UTF8.encode_hash(tags)
        )
      end

      # Report a distribution metric.
      #
      # @since 2.6.0
      # @param name [String, Symbol] The name of the metric.
      # @param value [Integer, Float] The value of the metric.
      # @param tags [Hash<String, Object>] The tags for the metric. The Hash
      #   keys can be either a String or a Symbol. The tag values can be a
      #   String, Symbol, Integer, Float, TrueClass or FalseClass.
      # @return [void]
      #
      # @see https://docs.appsignal.com/metrics/custom.html
      #   Metrics documentation
      def add_distribution_value(name, value, tags = {})
        name = Appsignal::Metrics::Name.convert(name)
        return unless name

        Appsignal::Backends.metrics.add_distribution_value(
          name,
          value,
          Appsignal::Utils::UTF8.encode_hash(tags)
        )
      end
    end
  end
end
