# frozen_string_literal: true

require "logger"

module Appsignal
  # Logger that flushes logs to the AppSignal logging service.
  #
  # @see https://docs.appsignal.com/logging/platforms/integrations/ruby.html
  #   AppSignal Ruby logging documentation.
  class Logger < ::Logger
    # A wrapper for a block that ensures it is only called once.
    # If called again, it will return the result of the first call.
    # This is useful for ensuring that a block is not executed multiple
    # times when it is broadcasted to multiple loggers.
    #
    # @!visibility private
    class BlockOnce
      def initialize(&block)
        @block = block
        @called = false
        @success = nil
        @result = nil
        @error = nil
      end

      def call(*args, **kwargs)
        if @called
          return @result if @success

          raise @error
        end

        @called = true
        @result = @block.call(*args, **kwargs)
        @success = true
        @result
      rescue StandardError => e
        @success = false
        @error = e
        raise @error
      end

      def to_proc
        method(:call).to_proc
      end
    end

    # @!visibility private
    PLAINTEXT = 0
    # @!visibility private
    LOGFMT = 1
    # @!visibility private
    JSON = 2
    # @!visibility private
    AUTODETECT = 3
    # @!visibility private
    FORMATS = [PLAINTEXT, LOGFMT, JSON, AUTODETECT].freeze
    # @!visibility private
    SEVERITY_MAP = {
      DEBUG => 2,
      INFO => 3,
      WARN => 5,
      ERROR => 6,
      FATAL => 7
    }.freeze

    # rubocop:disable Lint/MissingSuper

    # Create a new logger instance
    #
    # @param group [String] Name of the group for this logger.
    # @param level [Integer] Minimum log level to report. Log lines below this
    #   level will be ignored.
    # @param format [Integer] Format to use to parse log line attributes.
    # @param attributes [Hash<String, String>] Default attributes for all log lines.
    # @return [void]
    def initialize(group, level: INFO, format: AUTODETECT, attributes: {})
      raise TypeError, "group must be a string" unless group.is_a? String

      @group = group
      @level = level
      @format = validated_format(format)
      @mutex = Mutex.new
      @default_attributes = attributes
      @appsignal_attributes = attributes
      @loggers = []
    end
    # rubocop:enable Lint/MissingSuper

    # Logging severity threshold
    # @return [Integer]
    def level
      silenced_level || @level
    end

    # Sets the formatter for this logger and all broadcasted loggers.
    # @param formatter [Proc] The formatter to use for log messages.
    # @return [Proc]
    def formatter=(formatter)
      super
      @loggers.each do |logger|
        logger.formatter = formatter if logger.respond_to?(:formatter=)
      end
    end

    # We support the various methods in the Ruby
    # logger class by supplying this method.
    # @!visibility private
    def add(severity, message = nil, group = nil, &block)
      # If we do not need to broadcast to any loggers and the severity is
      # below the log level, we can return early.
      severity ||= UNKNOWN
      return true if severity < level && @loggers.empty?

      # If the logger is silenced, we do not log *or broadcast* messages
      # below the log level.
      silence_level = silenced_level
      return true if silence_level && severity < silence_level

      # Ensure that the block is only run once, even if several loggers
      # are being broadcasted to.
      block = BlockOnce.new(&block) unless block.nil?

      # If the group is not set, we use the default group.
      group = @group if group.nil?

      did_not_log = true

      @loggers.each do |logger|
        # Loggers should return true if they did *not* log the message.
        # If any of the broadcasted loggers logs the message, that counts
        # as having logged the message.
        did_not_log &&= logger.add(severity, message, group, &block)
      rescue
        nil
      end

      # If the severity is below the log level, we do not log the message.
      return did_not_log if severity < level

      message = block.call if block && message.nil?

      return if message.nil?

      if message.is_a?(Exception)
        error_message = Appsignal::Utils::UTF8.encode(message.message)
        first_line = Appsignal::Utils::UTF8.encode(message.backtrace&.first)
        message = "#{message.class}: #{error_message}"
        message = "#{message} (#{first_line})" if first_line
      end

      message = formatter.call(severity, Time.now, group, message) if formatter

      Appsignal::Backends.logger.emit(
        Appsignal::Utils::UTF8.encode(group),
        severity,
        @format,
        Appsignal::Utils::UTF8.encode(message.to_s),
        Appsignal::Utils::UTF8.encode_hash(appsignal_attributes)
      )

      false
    end
    alias log add

    # Log a debug level message
    # @param message [String] Message to log
    # @param attributes [Hash<String, Object>] Attributes to tag the log with
    # @return [void]
    def debug(message = nil, attributes = {}, &block)
      add_with_attributes(DEBUG, message, @group, attributes, &block)
    end

    # Log an info level message
    # @param message [String] Message to log
    # @param attributes [Hash<String, Object>] Attributes to tag the log with
    # @return [void]
    def info(message = nil, attributes = {}, &block)
      add_with_attributes(INFO, message, @group, attributes, &block)
    end

    # Log a warn level message
    # @param message [String] Message to log
    # @param attributes [Hash<String, Object>] Attributes to tag the log with
    # @return [void]
    def warn(message = nil, attributes = {}, &block)
      add_with_attributes(WARN, message, @group, attributes, &block)
    end

    # Log an error level message
    # @param message [String, Exception] Message to log
    # @param attributes [Hash<String, Object>] Attributes to tag the log with
    # @return [void]
    def error(message = nil, attributes = {}, &block)
      add_with_attributes(ERROR, message, @group, attributes, &block)
    end

    # Log a fatal level message
    # @param message [String, Exception] Message to log
    # @param attributes [Hash<String, Object>] Attributes to tag the log with
    # @return [void]
    def fatal(message = nil, attributes = {}, &block)
      add_with_attributes(FATAL, message, @group, attributes, &block)
    end

    # Log an info level message
    #
    # Returns the number of characters written.
    #
    # @param message [String] Message to log
    # @return [Integer]
    def <<(message)
      info(message)
      message.length
    end

    # Temporarily silences the logger to a specified level while executing a block.
    #
    # When using ActiveSupport::TaggedLogging without the broadcast feature,
    # the passed logger is required to respond to the `silence` method.
    #
    # Reference links:
    #
    # - https://github.com/rails/rails/blob/e11ebc04cfbe41c06cdfb70ee5a9fdbbd98bb263/activesupport/lib/active_support/logger.rb#L60-L76
    # - https://github.com/rails/rails/blob/e11ebc04cfbe41c06cdfb70ee5a9fdbbd98bb263/activesupport/lib/active_support/logger_silence.rb
    #
    # The silencing only applies to the current thread (or fiber), so
    # overlapping calls do not affect each other.
    #
    # @param severity [Integer] The minimum severity level to log during the block.
    # @return [Object] The return value of the block.
    def silence(severity = ERROR, &block)
      previous_level = silenced_level
      Thread.current[silenced_level_key] = severity
      block.call(self)
    ensure
      Thread.current[silenced_level_key] = previous_level
    end

    # Adds a logger to broadcast log messages to.
    #
    # This implementation of the broadcasting logic exists here in the
    # AppSignal Ruby gem, because it doesn't work in Rails using tagged logging.
    # It would log a log line as many times as there are `Rails.logger.tagged`
    # calls wrapping it.
    #
    # For example, this setup with one log line:
    #
    # ```ruby
    # appsignal_logger = Appsignal::Logger.new("rails")
    # Rails.logger.broadcast_to(appsignal_logger)
    #
    # Rails.logger.tagged("my tag") do
    #   Rails.logger.tagged("my nested tag") do
    #     Rails.logger.info("Nested log")
    #   end
    # end
    # ```
    #
    # Is logged as the following to the AppSignal logger.
    # Each combination of tags is sent separately.
    #
    # ```
    # Nested log
    # [my nested tag] Nested log
    # [my tag] Nested log
    # [my tag] [my nested tag] Nested log
    # ```
    #
    # Once it's fixed in Rails, it can be removed here.
    #
    # Related issues and PRs:
    #
    # - https://github.com/rails/rails/issues/46084
    # - https://github.com/rails/rails/issues/44668
    # - https://github.com/rails/rails/pull/53105
    # - https://github.com/rails/rails/pull/49771
    #
    # Another issue was that the Rails `.broadcast_to` implementation in
    # `ActiveSupport::BroadcastLogger` will run the block passed to `.tagged`
    # as many times as there are loggers.
    # Very early in the Rails execution stack, a middleware runs
    # `logger.tagged(...) { @app.call(env) }`.
    # This would cause the request handler to run twice, and it also causes
    # the Rack response to be an array of Rack responses instead,
    # which breaks the app entirely.
    #
    # Related issues:
    #
    # - https://github.com/rails/rails/issues/49745
    # - https://github.com/rails/rails/issues/49745#issuecomment-1775100622
    #
    # @param logger [Logger] The logger to add to the broadcast list.
    # @return [Array<Logger>]
    def broadcast_to(logger)
      @loggers << logger
    end

    private

    attr_reader :default_attributes, :appsignal_attributes

    # `Thread#[]` is local to the current fiber. The key includes the object ID,
    # so that each logger, including clones of it, is silenced on its own.
    def silenced_level_key
      :"appsignal_logger_silenced_level_#{object_id}"
    end

    def silenced_level
      Thread.current[silenced_level_key]
    end

    def add_with_attributes(severity, message, group, attributes, &block)
      @appsignal_attributes = default_attributes.merge(attributes)
      add(severity, message, group, &block)
    ensure
      @appsignal_attributes = default_attributes
    end

    def validated_format(format)
      return format if FORMATS.include?(format)

      Appsignal.internal_logger.warn(
        "Unknown Appsignal::Logger format #{format.inspect}; falling back to AUTODETECT"
      )
      AUTODETECT
    end
  end
end
