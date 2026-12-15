describe Appsignal::Hooks::RedisClientHook do
  let(:options) { {} }

  # Our integration is prepended once the hooks are installed, so skip past
  # it to check the driver's own `write` method.
  def driver_write_method(klass)
    method = klass.instance_method(:write)
    method = method.super_method until method.owner == klass
    method
  end

  if DependencyHelper.redis_client_present?
    context "with redis-client" do
      context "with instrumentation enabled" do
        describe "#dependencies_present?" do
          before { start_agent(:options => options) }
          subject { described_class.new.dependencies_present? }

          context "with gem version new than 0.14.0" do
            before { stub_const("RedisClient::VERSION", "1.2.3") }

            it { is_expected.to be_truthy }
          end

          context "with gem version 0.14.0" do
            before { stub_const("RedisClient::VERSION", "0.14.0") }

            it { is_expected.to be_truthy }
          end

          context "with gem version older than 0.14.0" do
            before { stub_const("RedisClient::VERSION", "0.13.9") }

            it { is_expected.to be_falsy }
          end
        end

        context "with rest-client gem" do
          describe "integration" do
            let(:options) { { :instrument_redis => true } }

            context "install" do
              before do
                start_agent(:options => options)
                Appsignal::Hooks.load_hooks
              end

              it "includes the integration for the ruby connection" do
                # Test if the last included module (prepended module) was our
                # integration. That's not certain with the assertions below
                # because we have to overwrite the `process` method for the test.
                expect(RedisClient::RubyConnection.included_modules.first)
                  .to eql(Appsignal::Integrations::RedisClientIntegration)
              end
            end

            context "requirements" do
              before { start_agent(:options => options) }

              it "driver should have the write method" do
                # Since we stub the driver class below, to make sure that we don't
                # create a real connection, the test won't fail if the method definition
                # is changed.
                # The integration reads the command from the first argument and passes
                # on any other arguments, like the deadline of redis-client 0.32 and newer.
                method = driver_write_method(RedisClient::RubyConnection)
                # `:req` is the type of the first parameter: a required positional argument.
                expect(method.parameters.first&.first).to eql(:req)
              end
            end

            context "instrumentation" do
              let(:client_config) { RedisClient::Config.new(:id => "stub_id") }
              before do
                # Stub RedisClient::RubyConnection class so that it doesn't perform an actual
                # Redis query. This class will be included (prepended) with the
                # AppSignal Redis integration.
                stub_const("RedisClient::RubyConnection", Class.new do
                  def initialize(config)
                    @config = config
                  end

                  def write(_commands)
                    "stub_write"
                  end
                end)
                # Load the integration again for the stubbed RedisClient::RubyConnection class.
                # Call it directly because {Appsignal::Hooks.load_hooks} keeps
                # track if it was installed already or not.
                Appsignal::Hooks::RedisClientHook.new.install
              end

              describe "a redis call" do
                def perform
                  RedisClient::RubyConnection.new(client_config).write([:get, "key"])
                end

                it "in agent mode", :agent_mode do
                  start_agent
                  transaction = http_request_transaction
                  set_current_transaction(transaction)
                  expect(perform).to eql("stub_write")

                  expect(transaction).to include_event(
                    "name" => "query.redis",
                    "body" => "get ?",
                    "title" => "stub_id"
                  )
                end

                it "in collector mode", :collector_mode do
                  start_collector_agent
                  transaction = http_request_transaction
                  set_current_transaction(transaction)
                  expect(perform).to eql("stub_write")
                  Appsignal::Transaction.complete_current!

                  expect(event_spans.size).to eq(1)
                  span = event_spans.first
                  expect(span.name).to eq("query.redis (stub_id)")
                  expect(span.kind).to eq(:client)
                  expect(span.parent_span_id).to eq(root_span.span_id)
                  expect(span.attributes["appsignal.body"]).to eq("get ?")
                  expect(event_category(span)).to eq("query.redis")
                  expect(scope_of(span)).to eq(["appsignal-ruby/redis_client", Appsignal::VERSION])
                  expect(span.attributes["db.system.name"]).to eq("redis")
                  # The command name, in the case the application wrote it.
                  expect(span.attributes["db.operation.name"]).to eq("get")
                  # The index of the database the connection is on, as a String.
                  expect(span.attributes["db.namespace"]).to eq("0")
                  expect(span.attributes).not_to have_key("db.query.text")
                end
              end

              describe "a redis call with a deadline" do
                before do
                  # redis-client 0.32 and newer pass a deadline to the driver.
                  stub_const("RedisClient::RubyConnection", Class.new do
                    attr_reader :deadline

                    def initialize(config)
                      @config = config
                    end

                    def write(_commands, deadline = nil)
                      @deadline = deadline
                      "stub_write"
                    end
                  end)
                  Appsignal::Hooks::RedisClientHook.new.install
                end

                it "passes the deadline to the driver", :agent_mode do
                  start_agent
                  transaction = http_request_transaction
                  set_current_transaction(transaction)
                  connection = RedisClient::RubyConnection.new(client_config)
                  expect(connection.write([:get, "key"], 1.5)).to eql("stub_write")
                  expect(connection.deadline).to eql(1.5)

                  expect(transaction).to include_event(
                    "name" => "query.redis",
                    "body" => "get ?",
                    "title" => "stub_id"
                  )
                end
              end

              describe "a redis script call" do
                let(:script) { "return redis.call('set',KEYS[1],ARGV[1])" }

                def perform
                  keys = ["foo"]
                  argv = ["bar"]
                  RedisClient::RubyConnection.new(client_config)
                    .write([:eval, script, keys.size, keys, argv])
                end

                it "in agent mode", :agent_mode do
                  start_agent
                  transaction = http_request_transaction
                  set_current_transaction(transaction)
                  expect(perform).to eql("stub_write")

                  expect(transaction).to include_event(
                    "name" => "query.redis",
                    "body" => "#{script} ? ?",
                    "title" => "stub_id"
                  )
                end

                it "in collector mode", :collector_mode do
                  start_collector_agent
                  transaction = http_request_transaction
                  set_current_transaction(transaction)
                  expect(perform).to eql("stub_write")
                  Appsignal::Transaction.complete_current!

                  expect(event_spans.size).to eq(1)
                  span = event_spans.first
                  expect(span.name).to eq("query.redis (stub_id)")
                  expect(span.kind).to eq(:client)
                  expect(span.parent_span_id).to eq(root_span.span_id)
                  expect(span.attributes["appsignal.body"]).to eq("#{script} ? ?")
                  expect(event_category(span)).to eq("query.redis")
                  expect(span.attributes["db.system.name"]).to eq("redis")
                  # A script is run with the EVAL command, so that is the operation.
                  # The script itself stays in the event body.
                  expect(span.attributes["db.operation.name"]).to eq("eval")
                  expect(span.attributes["db.namespace"]).to eq("0")
                  expect(span.attributes).not_to have_key("db.query.text")
                end
              end
            end
          end
        end

        if DependencyHelper.hiredis_client_present?
          context "with hiredis driver" do
            describe "integration" do
              let(:options) { { :instrument_redis => true } }

              context "install" do
                before do
                  start_agent(:options => options)
                  Appsignal::Hooks.load_hooks
                end

                it "includes the integration in the HiredisConnection class" do
                  # Test if the last included module (prepended module) was our
                  # integration. That's not certain with the assertions below
                  # because we have to overwrite the `process` method for the test.
                  expect(RedisClient::HiredisConnection.included_modules.first)
                    .to eql(Appsignal::Integrations::RedisClientIntegration)
                end
              end

              context "requirements" do
                before { start_agent(:options => options) }

                it "driver should have the write method" do
                  # Since we stub the driver class below, to make sure that we don't
                  # create a real connection, the test won't fail if the method definition
                  # is changed.
                  # The integration reads the command from the first argument and passes
                  # on any other arguments, like the deadline of hiredis-client 0.32 and newer.
                  method = driver_write_method(RedisClient::HiredisConnection)
                  # `:req` is the type of the first parameter: a required positional argument.
                  expect(method.parameters.first&.first).to eql(:req)
                end
              end

              context "instrumentation" do
                let(:client_config) { RedisClient::Config.new(:id => "stub_id") }
                before do
                  # Stub RedisClient::HiredisConnection class so that it doesn't perform an actual
                  # Redis query. This class will be included (prepended) with the
                  # AppSignal Redis integration.
                  stub_const("RedisClient::HiredisConnection", Class.new do
                    def initialize(config)
                      @config = config
                    end

                    def write(_commands)
                      "stub_write"
                    end
                  end)
                  # Load the integration again for the stubbed RedisClient::HiredisConnection class.
                  # Call it directly because {Appsignal::Hooks.load_hooks} keeps
                  # track if it was installed already or not.
                  Appsignal::Hooks::RedisClientHook.new.install
                end

                describe "a redis call" do
                  def perform
                    RedisClient::HiredisConnection.new(client_config).write([:get, "key"])
                  end

                  it "in agent mode", :agent_mode do
                    start_agent
                    transaction = http_request_transaction
                    set_current_transaction(transaction)
                    expect(perform).to eql("stub_write")

                    expect(transaction).to include_event(
                      "name" => "query.redis",
                      "body" => "get ?",
                      "title" => "stub_id"
                    )
                  end

                  it "in collector mode", :collector_mode do
                    start_collector_agent
                    transaction = http_request_transaction
                    set_current_transaction(transaction)
                    expect(perform).to eql("stub_write")
                    Appsignal::Transaction.complete_current!

                    expect(event_spans.size).to eq(1)
                    span = event_spans.first
                    expect(span.name).to eq("query.redis (stub_id)")
                    expect(span.parent_span_id).to eq(root_span.span_id)
                    expect(span.attributes["appsignal.body"]).to eq("get ?")
                    expect(event_category(span)).to eq("query.redis")
                    expect(span.attributes["db.system.name"]).to eq("redis")
                    # The command name, in the case the application wrote it.
                    expect(span.attributes["db.operation.name"]).to eq("get")
                    # The index of the database the connection is on, as a String.
                    expect(span.attributes["db.namespace"]).to eq("0")
                    expect(span.attributes).not_to have_key("db.query.text")
                  end
                end

                describe "a redis call with a deadline" do
                  before do
                    # hiredis-client 0.32 and newer pass a deadline to the driver.
                    stub_const("RedisClient::HiredisConnection", Class.new do
                      attr_reader :deadline

                      def initialize(config)
                        @config = config
                      end

                      def write(_commands, deadline = nil)
                        @deadline = deadline
                        "stub_write"
                      end
                    end)
                    Appsignal::Hooks::RedisClientHook.new.install
                  end

                  it "passes the deadline to the driver", :agent_mode do
                    start_agent
                    transaction = http_request_transaction
                    set_current_transaction(transaction)
                    connection = RedisClient::HiredisConnection.new(client_config)
                    expect(connection.write([:get, "key"], 1.5)).to eql("stub_write")
                    expect(connection.deadline).to eql(1.5)

                    expect(transaction).to include_event(
                      "name" => "query.redis",
                      "body" => "get ?",
                      "title" => "stub_id"
                    )
                  end
                end

                describe "a redis script call" do
                  let(:script) { "return redis.call('set',KEYS[1],ARGV[1])" }

                  def perform
                    keys = ["foo"]
                    argv = ["bar"]
                    RedisClient::HiredisConnection.new(client_config)
                      .write([:eval, script, keys.size, keys, argv])
                  end

                  it "in agent mode", :agent_mode do
                    start_agent
                    transaction = http_request_transaction
                    set_current_transaction(transaction)
                    expect(perform).to eql("stub_write")

                    expect(transaction).to include_event(
                      "name" => "query.redis",
                      "body" => "#{script} ? ?",
                      "title" => "stub_id"
                    )
                  end

                  it "in collector mode", :collector_mode do
                    start_collector_agent
                    transaction = http_request_transaction
                    set_current_transaction(transaction)
                    expect(perform).to eql("stub_write")
                    Appsignal::Transaction.complete_current!

                    expect(event_spans.size).to eq(1)
                    span = event_spans.first
                    expect(span.name).to eq("query.redis (stub_id)")
                    expect(span.parent_span_id).to eq(root_span.span_id)
                    expect(span.attributes["appsignal.body"]).to eq("#{script} ? ?")
                    expect(event_category(span)).to eq("query.redis")
                    expect(span.attributes["db.system.name"]).to eq("redis")
                    # A script is run with the EVAL command, so that is the operation.
                    # The script itself stays in the event body.
                    expect(span.attributes["db.operation.name"]).to eq("eval")
                    expect(span.attributes["db.namespace"]).to eq("0")
                    expect(span.attributes).not_to have_key("db.query.text")
                  end
                end
              end
            end
          end
        end
      end

      context "with instrumentation disabled" do
        let(:options) { { :instrument_redis => false } }

        describe "#dependencies_present?" do
          before { start_agent(:options => options) }
          subject { described_class.new.dependencies_present? }

          it { is_expected.to be_falsy }
        end
      end
    end
  else
    context "without redis-client" do
      describe "#dependencies_present?" do
        before { start_agent(:options => options) }
        subject { described_class.new.dependencies_present? }

        it { is_expected.to be_falsy }
      end
    end
  end
end
