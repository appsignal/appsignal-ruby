module Appsignal
  class << self
    attr_writer :testing

    remove_method :testing?

    def testing?
      @testing = true unless defined?(@testing)
      @testing
    end

    def clear_started!
      return unless instance_variable_defined?(:@started)

      remove_instance_variable(:@started)
    end

    def clear_config!
      @config = nil
    end

    def clear!
      remove_instance_variable(:@dsl_config_file_loaded) if defined?(@dsl_config_file_loaded)
      remove_instance_variable(:@config_error) if defined?(@config_error)
      Appsignal.internal_logger = nil

      clear_started!
      clear_config!
    end
  end

  class Config
    def self.clear_loader_defaults!
      @loader_defaults = nil
    end
  end

  module Loaders
    def self.clear!
      Appsignal::Config.clear_loader_defaults!
      loaders.reject! do |key, _value|
        Appsignal::Testing.registered_loaders.include?(key)
      end
      @instances = nil
    end
  end

  module CheckIn
    class << self
      def clear!
        @transmitter = nil
        @scheduler = nil
      end
    end
  end

  module Metrics
    module Name
      def self.clear!
        MUTEX.synchronize { WARNED.clear }
      end
    end
  end

  module Testing
    class << self
      def store
        @store ||= {}
      end

      def registered_loaders
        @registered_loaders ||= Set.new
      end

      def without_testing
        original_testing = Appsignal.testing?
        Appsignal.testing = false
        yield
      ensure
        Appsignal.testing = original_testing
      end

      def transactions
        @transactions ||= []
      end

      def clear!
        store.clear
        transactions.clear
        registered_loaders.clear
      end

      attr_writer :keep_transactions, :sample_transactions

      # @see TransactionHelpers#keep_transactions
      def keep_transactions?
        defined?(@keep_transactions) ? @keep_transactions : false
      end

      # @see TransactionHelpers#keep_transactions
      def sample_transactions?
        sample = defined?(@sample_transactions) ? @sample_transactions : nil
        if sample.nil?
          keep_transactions?
        else
          @sample_transactions
        end
      end
    end
  end

  class Extension
    class Transaction
      if Appsignal.extension_loaded?
        attr_reader :queue_start
        alias original_set_queue_start set_queue_start
        # Temporary helper until the extension returns this information
        # https://github.com/appsignal/appsignal-agent/issues/293
        def set_queue_start(start)
          @queue_start = start
          original_set_queue_start(start)
        end
      end

      alias original_finish finish if method_defined? :finish

      # Override default {Extension::Transaction#finish} behavior to always
      # return true, which tells the transaction to add its sample data (unless
      # used in combination with {TransactionHelpers#keep_transactions}
      # `:sample => false`). This allows us to use
      # {Appsignal::Transaction#to_h} without relying on the extension sampling
      # behavior.
      #
      # @see TransactionHelpers#keep_transactions
      def finish(*args)
        return_value = original_finish(*args)
        return_value = true if Appsignal::Testing.sample_transactions?
        return_value
      end

      alias original_complete complete if method_defined? :complete

      # Override default {Extension::Transaction#complete} behavior to
      # store the transaction JSON before the transaction is completed
      # and it's no longer possible to request the transaction JSON.
      #
      # @see TransactionHelpers#keep_transactions
      # @see #_completed?
      def complete
        @completed = true # see {#_completed?} method
        @transaction_json = to_json if Appsignal::Testing.keep_transactions?
        original_complete
      end

      # Returns true when the Transaction was completed.
      # {Appsignal::Extension::Transaction.complete} was called.
      #
      # @return [Boolean] returns if the transaction was completed.
      def _completed?
        @completed || false
      end

      alias original_to_json to_json if method_defined? :to_json

      # Override default {Extension::Transaction#to_json} behavior to
      # return the stored the transaction JSON when the transaction was
      # completed.
      #
      # @see TransactionHelpers#keep_transactions
      def to_json # rubocop:disable Lint/ToJSON
        if defined? @transaction_json
          @transaction_json
        else
          original_to_json
        end
      end
    end
  end
end

module AppsignalTest
  module Transaction
    module ClassMethods
      def self.extended(base)
        base.attr_reader :backend, :error_blocks
      end

      # Override the {Appsignal::Transaction.new} method so we can track which
      # transactions are created on the {Appsignal::Testing.transactions} list.
      #
      # @see TransactionHelpers#last_transaction
      def new(...)
        transaction = super
        Appsignal::Testing.transactions << transaction
        transaction
      end
    end

    module InstanceMethods
      def _sample
        sample_data
      end
    end
  end

  # Test-only introspection for the transaction backends. These let matchers and
  # specs read back internal state; they are not part of the production backend
  # contract (see `Appsignal::Transaction::BaseBackend`).
  module ExtensionBackend
    def queue_start
      @handle.queue_start
    end

    def _completed?
      @handle._completed?
    end
  end

  module OpenTelemetryBackend
    def queue_start
      nil
    end

    def _completed?
      @completed
    end
  end
end

Appsignal::Transaction.extend(AppsignalTest::Transaction::ClassMethods)
Appsignal::Transaction.prepend(AppsignalTest::Transaction::InstanceMethods)
Appsignal::Transaction::ExtensionBackend.prepend(AppsignalTest::ExtensionBackend)
Appsignal::Transaction::OpenTelemetryBackend.prepend(AppsignalTest::OpenTelemetryBackend)
