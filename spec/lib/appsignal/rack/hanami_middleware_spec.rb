require "appsignal/rack/hanami_middleware"

if DependencyHelper.hanami2_present?
  describe Appsignal::Rack::HanamiMiddleware do
    let(:app) { double(:call => true) }
    let(:router_params) { nil }
    let(:env) do
      options = {}
      options["router.params"] = router_params if router_params
      Rack::MockRequest.env_for(
        "/some/path",
        options
      )
    end
    let(:middleware) { Appsignal::Rack::HanamiMiddleware.new(app, {}) }

    def make_request(env)
      if DependencyHelper.hanami2_2_present?
        instance =
          Class.new do
            def self.name
              "HanamiApp::Actions::Books::Index"
            end
          end.new
        env["hanami.action_instance"] = instance
      end
      middleware.call(env)
    end

    context "without params" do
      describe "sets no request parameters on the transaction" do
        def perform
          make_request(env)
        end

        it "in agent mode", :agent_mode do
          start_agent
          perform

          expect(last_transaction).to_not include_params
        end

        it "in collector mode", :collector_mode do
          start_collector_agent
          perform

          expect(root_span.attributes.keys).to_not include("appsignal.request.payload")
        end
      end
    end

    context "with params" do
      let(:router_params) { { "param1" => "value1", "param2" => "value2" } }

      describe "sets request parameters on the transaction" do
        def perform
          make_request(env)
        end

        it "in agent mode", :agent_mode do
          start_agent
          perform

          expect(last_transaction).to include_params("param1" => "value1", "param2" => "value2")
        end

        it "in collector mode", :collector_mode do
          start_collector_agent
          perform

          expect(root_span.kind).to eq(:server)
          expect(scope_of(root_span)).to eq(["appsignal-ruby/hanami", Appsignal::VERSION])
          params = JSON.parse(root_span.attributes["appsignal.request.payload"])
          expect(params).to include("param1" => "value1", "param2" => "value2")
        end
      end
    end

    context "with a JSON request body" do
      let(:app) do
        action = Class.new(Hanami::Action) do
          config.formats.accept(:json) if DependencyHelper.hanami3_present?

          def handle(_request, response)
            response.body = "ok"
          end
        end
        router = Hanami::Router.new { post "/books/:id", :to => action.new }
        # Hanami 2 parses the request body in a middleware in front of the
        # router, and Hanami 3 in the action.
        if DependencyHelper.hanami3_present?
          router
        else
          require "hanami/middleware/body_parser"
          Hanami::Middleware::BodyParser.new(router, :json)
        end
      end
      let(:body) { { "book" => { "title" => "Dune" } } }
      let(:env) do
        Rack::MockRequest.env_for(
          "/books/1?query=search",
          :method => "POST",
          :input => JSON.dump(body),
          "CONTENT_TYPE" => "application/json"
        )
      end
      let(:expected_params) do
        { "id" => "1", "query" => "search", "book" => { "title" => "Dune" } }
      end

      describe "sets the path, query and body parameters on the transaction" do
        def perform
          middleware.call(env)
        end

        it "in agent mode", :agent_mode do
          start_agent
          perform

          expect(last_transaction).to include_params(expected_params)
        end

        it "in collector mode", :collector_mode do
          start_collector_agent
          perform

          params = JSON.parse(root_span.attributes["appsignal.request.payload"])
          expect(params).to include(expected_params)
        end
      end

      context "with a body parameter named like a path parameter" do
        let(:body) { { "id" => "2" } }

        describe "sets the path parameter on the transaction" do
          def perform
            middleware.call(env)
          end

          it "in agent mode", :agent_mode do
            start_agent
            perform

            expect(last_transaction).to include_params("id" => "1")
          end

          it "in collector mode", :collector_mode do
            start_collector_agent
            perform

            params = JSON.parse(root_span.attributes["appsignal.request.payload"])
            expect(params).to include("id" => "1")
          end
        end
      end
    end

    describe "reports a process_action.hanami event" do
      def perform
        make_request(env)
      end

      it "in agent mode", :agent_mode do
        start_agent
        perform

        expect(last_transaction).to include_event("name" => "process_action.hanami")
      end

      it "in collector mode", :collector_mode do
        start_collector_agent
        perform

        span = event_spans.find { |s| s.name == "process_action.hanami" }
        expect(span).not_to be_nil
        expect(span.parent_span_id).to eq(root_span.span_id)
      end
    end

    if DependencyHelper.hanami2_2_present?
      describe "sets action name on the transaction" do
        def perform
          make_request(env)
        end

        it "in agent mode", :agent_mode do
          start_agent
          perform

          expect(last_transaction).to have_action("HanamiApp::Actions::Books::Index")
        end

        it "in collector mode", :collector_mode do
          start_collector_agent
          perform

          expect(root_span.name).to eq("HanamiApp::Actions::Books::Index")
          expect(root_span.attributes["appsignal.action_name"])
            .to eq("HanamiApp::Actions::Books::Index")
        end
      end
    end
  end
end
