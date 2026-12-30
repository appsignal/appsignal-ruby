describe Appsignal::Hooks::AtExit do
  describe ".install" do
    # The mode contexts run `start_agent`; thread the at_exit options through.
    let(:start_agent_args) { { :options => options } }

    context "with :enable_at_exit_reporter == true" do
      let(:options) { { :enable_at_exit_reporter => true } }

      it_in_both_modes "installs the at_exit hook" do
        expect(Appsignal::Hooks::AtExit::AtExitCallback).to receive(:call)

        expect(Kernel).to receive(:at_exit).with(no_args) do |*_args, &block|
          block.call
        end

        described_class.new.install
      end
    end

    context "with :enable_at_exit_reporter == false" do
      let(:options) { { :enable_at_exit_reporter => false } }

      it_in_both_modes "doesn't install the at_exit hook" do
        expect(Kernel).to_not receive(:at_exit)
      end
    end
  end
end

describe Appsignal::Hooks::AtExit::AtExitCallback do
  let(:start_agent_args) { { :options => options } }

  def with_error(error_class, error_message)
    raise error_class, error_message
  rescue error_class => error
    yield error
  end

  def call_callback
    Appsignal::Hooks::AtExit::AtExitCallback.call
  end

  context "when enable_at_exit_reporter is true" do
    let(:options) do
      {
        :enable_at_exit_reporter => true,
        :enable_at_exit_hook => "on_error"
      }
    end

    it_in_both_modes "reports no transaction if the process didn't exit with an error" do
      expect(Appsignal).to_not receive(:stop)
      logs =
        capture_logs do
          expect do
            call_callback
          end.to_not(change { created_transactions.count })
        end

      expect(logs).to_not contains_log(:error, "Appsignal.report_error: Cannot add error.")
    end

    describe "reports an error if there's an unhandled error" do
      def perform
        with_error(ExampleException, "error message") do
          call_callback
        end
      end

      it "in agent mode", :agent_mode do
        start_agent(**start_agent_args)
        expect(Appsignal).to receive(:stop).with("at_exit")
        expect { perform }.to change { created_transactions.count }.by(1)

        transaction = last_transaction
        expect(transaction).to have_namespace("unhandled")
        expect(transaction).to have_error("ExampleException", "error message")
      end

      it "in collector mode", :collector_mode do
        start_collector_agent
        expect(Appsignal).to receive(:stop).with("at_exit")
        expect { perform }.to change { created_transactions.count }.by(1)

        expect(root_span.attributes["appsignal.namespace"]).to eq("unhandled")
        expect(scope_of(root_span)).to eq(["appsignal-ruby/at_exit", Appsignal::VERSION])
        event = root_span.events.find { |e| e.name == "exception" }
        expect(event).not_to be_nil
        expect(event.attributes["exception.type"]).to eq("ExampleException")
        expect(event.attributes["exception.message"]).to eq("error message")
        expect(event.attributes["exception.stacktrace"]).to be_a(String)
        expect(event.attributes["appsignal.alert_this_error"]).to eq(true)
        expect(root_span.status.code).to eq(::OpenTelemetry::Trace::Status::ERROR)
      end
    end

    it_in_both_modes "doesn't report the error if it is also the last error reported" do
      expect(Appsignal).to_not receive(:stop)
      with_error(ExampleException, "error message") do |error|
        Appsignal.report_error(error)
        expect(created_transactions.count).to eq(1)

        expect do
          call_callback
        end.to_not change { created_transactions.count }.from(1)
      end
    end

    it_in_both_modes "doesn't report a wrapper exception if its cause is the last error reported" do
      Appsignal::Transaction.wrapper_exceptions << "ExampleException"
      expect(Appsignal).to_not receive(:stop)
      begin
        begin
          raise ExampleStandardError, "error cause"
        rescue
          raise ExampleException, "error wrapper"
        end
      rescue ExampleException => error
        Appsignal.report_error(error)
        expect(created_transactions.count).to eq(1)

        expect do
          call_callback
        end.to_not change { created_transactions.count }.from(1)
      end
    end

    it_in_both_modes "doesn't report the error if it is a SystemExit exception" do
      expect(Appsignal).to_not receive(:stop)
      with_error(SystemExit, "error message") do |error|
        Appsignal.report_error(error)
        expect(created_transactions.count).to eq(1)

        expect do
          call_callback
        end.to_not change { created_transactions.count }.from(1)
      end
    end

    it_in_both_modes "doesn't report the error if it is a SignalException exception" do
      expect(Appsignal).to_not receive(:stop)
      with_error(SignalException, "TERM") do |error|
        Appsignal.report_error(error)
        expect(created_transactions.count).to eq(1)

        expect do
          call_callback
        end.to_not change { created_transactions.count }.from(1)
      end
    end
  end

  context "when enable_at_exit_reporter is false" do
    let(:options) do
      {
        :enable_at_exit_reporter => false,
        :enable_at_exit_hook => "never" # Turned off to speed up the tests
      }
    end

    it_in_both_modes "reports no error if the process didn't exit with an error" do
      expect(Appsignal).to_not receive(:stop)
      logs =
        capture_logs do
          expect do
            call_callback
          end.to_not(change { created_transactions.count })
        end

      expect(logs).to_not contains_log(:error, "Appsignal.report_error: Cannot add error.")
    end

    it_in_both_modes "reports no error if there's an unhandled error" do
      expect(Appsignal).to_not receive(:stop)
      logs =
        capture_logs do
          expect do
            with_error(ExampleException, "error message") do
              call_callback
            end
          end.to_not(change { created_transactions.count })
        end

      expect(logs).to_not contains_log(:error, "Appsignal.report_error: Cannot add error.")
    end
  end

  context "when enable_at_exit_hook is true" do
    let(:options) { { :enable_at_exit_hook => "always" } }

    it_in_both_modes "calls Appsignal.stop" do
      expect(Appsignal).to receive(:stop).with("at_exit")
      call_callback
    end
  end

  context "when enable_at_exit_hook is false" do
    let(:options) { { :enable_at_exit_hook => false } }

    it_in_both_modes "does not call Appsignal.stop" do
      expect(Appsignal).to_not receive(:stop).with("at_exit")
      call_callback
    end
  end
end
