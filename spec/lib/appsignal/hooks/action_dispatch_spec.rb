describe Appsignal::Hooks::ActionDispatchHook do
  if DependencyHelper.rails_present?
    context "with ActionDispatch" do
      describe "#dependencies_present?" do
        subject { described_class.new.dependencies_present? }

        it { is_expected.to be_truthy }
      end

      describe "#install" do
        before { start_agent }

        it "is installed from the registered hooks" do
          hook = Appsignal::Hooks.hooks[:action_dispatch]
          hook.instance_variable_set(:@installed, false)
          hook.try_to_install(:action_dispatch)

          expect(Appsignal::Transaction.wrapper_exceptions).to include("ActionView::Template::Error")
        end

        it "adds Rails' wrapper exceptions to the transaction's wrapper exceptions" do
          described_class.new.install

          expect(Appsignal::Transaction.wrapper_exceptions)
            .to include(*ActionDispatch::ExceptionWrapper.wrapper_exceptions)
        end

        it "reports the error an Action View template raised" do
          require "action_view"
          described_class.new.install

          template = ActionView::Template.new(
            "<% raise ExampleStandardError, 'error in template' %>",
            "#{Appsignal.config.root_path}/app/views/posts/show.html.erb",
            ActionView::Template::Handlers::ERB,
            :locals => [],
            :format => :html
          )
          error =
            begin
              template.render(ActionView::Base.with_empty_template_cache.empty, {})
            rescue ActionView::Template::Error => e
              e
            end
          transaction = create_transaction
          transaction.add_error(error)
          keep_transactions { transaction.complete }

          expect(transaction).to have_error("ExampleStandardError", "error in template")
          expect(transaction).to include_tags("wrapped_by" => "ActionView::Template::Error")
        end
      end
    end
  else
    context "without ActionDispatch" do
      describe "#dependencies_present?" do
        subject { described_class.new.dependencies_present? }

        it { is_expected.to be_falsy }
      end
    end
  end
end
