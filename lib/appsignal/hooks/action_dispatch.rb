# frozen_string_literal: true

module Appsignal
  class Hooks
    # @!visibility private
    class ActionDispatchHook < Appsignal::Hooks::Hook
      register :action_dispatch

      def dependencies_present?
        defined?(::ActionDispatch::ExceptionWrapper) &&
          ::ActionDispatch::ExceptionWrapper.respond_to?(:wrapper_exceptions)
      end

      def install
        Appsignal::Transaction.wrapper_exceptions
          .merge(::ActionDispatch::ExceptionWrapper.wrapper_exceptions)
      end
    end
  end
end
