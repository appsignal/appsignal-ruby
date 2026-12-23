# frozen_string_literal: true

module Appsignal
  module Rack
    # @api private
    class HanamiMiddleware < AbstractMiddleware
      def initialize(app, options = {})
        options[:params_method] = nil
        options[:instrument_event_name] ||= "process_action.hanami"
        options[:opentelemetry_scope] ||= ["appsignal-ruby/hanami", Appsignal::VERSION]
        super
      end

      private

      HANAMI_ACTION_INSTANCE = "hanami.action_instance"
      HANAMI_ACTION_BODY_PARAMS = "hanami.action.body_params"
      ROUTER_PARAMS = "router.params"
      ROUTER_PATH_PARAMS = "router.path_params"
      private_constant :HANAMI_ACTION_INSTANCE, :HANAMI_ACTION_BODY_PARAMS, :ROUTER_PARAMS,
        :ROUTER_PATH_PARAMS

      def add_transaction_metadata_after(transaction, request)
        action_name = fetch_hanami_action(request.env)
        transaction.set_action_if_nil(action_name) if action_name
        transaction.add_request_payload { params_for(request) }
      end

      def params_for(request)
        router_params = request.env.fetch(ROUTER_PARAMS, nil)
        # Hanami 3 parses the request body in the action, and leaves the body
        # params out of the router params.
        body_params = request.env.fetch(HANAMI_ACTION_BODY_PARAMS, nil)
        return router_params unless body_params

        # Hanami gives the path params precedence over the body params.
        path_params = request.env.fetch(ROUTER_PATH_PARAMS) do
          # Hanami Router before 3.1 does not keep the path params apart. Like
          # Hanami, take its String params to be the path params.
          router_params&.select { |_key, value| value.is_a?(String) }
        end
        (router_params || {})
          .merge(::Hanami::Router::Params.deep_symbolize(body_params))
          .merge(path_params&.compact || {})
      end

      def fetch_hanami_action(env)
        # This env key is available in Hanami 2.2+
        action_instance = env.fetch(HANAMI_ACTION_INSTANCE, nil)
        return unless action_instance

        action_instance.class.name
      end
    end
  end
end
