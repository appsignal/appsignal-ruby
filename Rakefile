# frozen_string_literal: true

require "bundler"
require "rubygems/package_task"
require "fileutils"
require "yaml"

VERSION_MANAGERS = {
  :chruby => {
    :env => "#!/bin/bash\nsource /usr/local/opt/chruby/share/chruby/chruby.sh",
    :switch_command => lambda { |version| "chruby #{version}" }
  },
  :rbenv => {
    :env => "#!/bin/bash",
    :switch_command => lambda { |version| "rbenv local #{version}" }
  },
  :rvm => {
    :env => "#!/bin/bash --login",
    :switch_command => lambda { |version| "rvm use --default #{version}" }
  }
}.freeze

SPEC_COVERAGE_AUDIT_JOB_NAME = "Spec coverage audit"

# Steps shared by every job. Reusing the same objects makes `YAML.dump`
# write YAML aliases instead of repeating the steps in every job, which
# keeps the workflow file under GitHub's 500 KB workflow file size limit.
CHECKOUT_STEP = {
  "name" => "Check out repository",
  "uses" => "actions/checkout@v4"
}.freeze
EXTENSION_STEPS = [
  {
    "name" => "Install gem extension",
    "run" => "./script/bundler_wrapper exec rake extension:install"
  },
  {
    "name" => "Print extension install report",
    "run" => "[ -e ext/install.report ] && cat ext/install.report || echo 'No ext/install.report file found'" # rubocop:disable Layout/LineLength
  },
  {
    "name" => "Print Makefile log file",
    "run" => "[ -f ext/mkmf.log ] && cat ext/mkmf.log || echo 'No ext/mkmf.log file found'"
  }
].freeze
INSTALL_RUBY_STEPS = Hash.new do |steps, ruby_version|
  steps[ruby_version] = {
    "name" => "Install Ruby",
    "uses" => "ruby/setup-ruby@v1",
    "with" => {
      "ruby-version" => ruby_version,
      "bundler-cache" => true
    }
  }
end

def build_job(ruby_version, ruby_gem: nil, runs_on: DEFAULT_RUNS_ON)
  name = "Ruby #{ruby_version}"
  name = "#{name} - #{ruby_gem}" if ruby_gem
  name = "#{name} (#{runs_on})" if runs_on != DEFAULT_RUNS_ON
  {
    "name" => name,
    "needs" => "validation",
    "runs-on" => runs_on,
    # Fail a stuck job instead of letting it run for GitHub's six hour default
    "timeout-minutes" => 30,
    "steps" => [CHECKOUT_STEP, INSTALL_RUBY_STEPS[ruby_version], *EXTENSION_STEPS]
  }
end

# Every test job uploads the example list its run wrote, named after the job so
# the audit can say which combination is missing one. Uploaded even when the run
# fails, because the list is written either way and the audit needs to tell a
# crashed job apart from a combination that legitimately runs nothing.
# A rerun of the job uploads under the same name and must replace the list of
# the attempt it reruns, or the audit may read that attempt's list instead.
def example_list_upload_step(key)
  {
    "name" => "Upload example list",
    "if" => "always()",
    "uses" => "actions/upload-artifact@v4",
    "with" => {
      "name" => key,
      "path" => "tmp/examples-*.json",
      "if-no-files-found" => "error",
      "retention-days" => 1,
      "overwrite" => true
    }
  }
end

# Compares the examples defined in the source against the union of every job's
# example list.
#
# It cannot wait for the test jobs through `needs`. Naming all 426 of them puts
# the workflow over a limit on how many dependency edges GitHub accepts, and
# GitHub then refuses to create the run without reporting anything: no run
# appears, the pull request shows no checks, and the runs API stays empty.
# Grouping the dependencies behind intermediate jobs does not help, because the
# same number of edges still has to exist. So this job starts with the others
# and waits by polling the run it belongs to.
def spec_coverage_audit_job
  {
    "name" => SPEC_COVERAGE_AUDIT_JOB_NAME,
    "needs" => "validation",
    "runs-on" => DEFAULT_RUNS_ON,
    # Reports without failing the build. The examples it currently finds are
    # covered by separate work; removing this line is what makes it enforcing.
    "continue-on-error" => true,
    # Long enough for the whole matrix, and short enough that a stuck job does
    # not hold a runner for the six hours GitHub would otherwise allow.
    "timeout-minutes" => 180,
    "permissions" => {
      "actions" => "read",
      "contents" => "read"
    },
    "steps" => [
      {
        "name" => "Check out repository",
        "uses" => "actions/checkout@v4"
      },
      {
        "name" => "Install Ruby",
        "uses" => "ruby/setup-ruby@v1",
        "with" => { "ruby-version" => "3.4" }
      },
      {
        "name" => "Wait for the test jobs to upload their example lists",
        "env" => { "GH_TOKEN" => "${{ secrets.GITHUB_TOKEN }}" },
        "run" => <<~SHELL
          jobs="repos/${{ github.repository }}/actions/runs/${{ github.run_id }}/jobs"
          filter='.jobs[]
            | select(.name != "#{SPEC_COVERAGE_AUDIT_JOB_NAME}")
            | select(.status != "completed")
            | .name'
          while :; do
            # On an API error gh prints the error response to STDOUT, so only
            # count the output when the request succeeded. A smaller page
            # size avoids the API timing out on runs with many jobs.
            if ! pending=$(gh api --paginate "$jobs?per_page=30" --jq "$filter"); then
              echo "Failed to fetch the jobs of this run. Retrying."
            elif [ -z "$pending" ]; then
              break
            else
              echo "Waiting for $(echo "$pending" | wc -l) jobs."
            fi
            sleep 60
          done
        SHELL
      },
      {
        "name" => "Download example lists",
        "uses" => "actions/download-artifact@v4",
        "with" => { "path" => "artifacts" }
      },
      {
        "name" => "Audit spec coverage",
        "run" => "ruby script/audit_spec_coverage.rb artifacts"
      }
    ]
  }
end

def build_matrix_key(ruby_version, ruby_gem: nil, runs_on: DEFAULT_RUNS_ON)
  base = "ruby_#{ruby_version}"
  base = "#{base}__#{ruby_gem}" if ruby_gem
  base = "#{base}_#{runs_on}"
  base.downcase.gsub(/\W/, "-")
end

def gems_with_gemfiles
  YAML.load_file("build_matrix.yml")["matrix"]["gems"].map { |g| g["gem"] }.freeze
end

GITHUB_ACTION_WORKFLOW_FILE = ".github/workflows/ci.yml"
PRIMARY_JOB_GEMSET = "no_dependencies"
DEFAULT_RUNS_ON = "ubuntu-latest"

COLLECTOR_GEMFILE_PARTIAL = "collector.rb"

namespace :build_matrix do
  namespace :gemfiles do
    # Generates a `<base>-collector.gemfile` next to each base gemfile. The
    # variant layers the optional OpenTelemetry gems (`gemfiles/collector.rb`)
    # on top of the base, so collector-mode test runs resolve them while the
    # base gemfiles (and the gemspec) stay OpenTelemetry-free. Regenerate
    # whenever a base gemfile is added or removed.
    task :generate do
      base_gemfiles =
        Dir["gemfiles/*.gemfile"]
          .map { |path| File.basename(path) }
          .reject { |name| name.end_with?("-collector.gemfile") }
          .sort

      base_gemfiles.each do |base|
        name = base.sub(/\.gemfile\z/, "")
        contents =
          "# DO NOT EDIT\n" \
            "# This is a generated file by the " \
            "`rake build_matrix:gemfiles:generate` task.\n" \
            "# It layers the optional OpenTelemetry gems (gemfiles/" \
            "#{COLLECTOR_GEMFILE_PARTIAL}) on top of #{base}.\n" \
            "\n" \
            "eval_gemfile File.expand_path(#{base.inspect}, __dir__)\n" \
            "eval_gemfile File.expand_path(" \
            "#{COLLECTOR_GEMFILE_PARTIAL.inspect}, __dir__)\n"
        File.write("gemfiles/#{name}-collector.gemfile", contents)
      end

      puts "Generated #{base_gemfiles.count} `-collector` gemfiles."
    end

    task :validate => :generate do
      output = `git status --porcelain gemfiles`
      if output.include?("-collector.gemfile")
        puts "The `-collector` gemfiles are out of date. The changes were not committed."
        puts "Please run `rake build_matrix:gemfiles:generate` and commit the changes."
        exit 1
      end
    end
  end

  namespace :github do
    task :generate do
      yaml = YAML.load_file("build_matrix.yml")
      matrix = yaml["matrix"]
      github = yaml["github"]

      builds = {}
      matrix["ruby"].each do |ruby|
        ruby_version = ruby["ruby"]
        gemset_for_ruby(ruby, matrix).each do |ruby_gem|
          next unless included_for_ruby?(matrix, ruby_gem, ruby)

          is_primary_job = ruby_gem["gem"] == PRIMARY_JOB_GEMSET
          job =
            if is_primary_job
              build_job(ruby_version)
            else
              build_job(ruby_version, :ruby_gem => ruby_gem["gem"])
            end
          job["env"] = matrix["env"]
            .merge("BUNDLE_GEMFILE" => "gemfiles/#{ruby_gem["gem"]}.gemfile")

          test_step = {
            "name" => "Run tests",
            "run" => "./script/bundler_wrapper exec rake test"
          }

          if is_primary_job
            job["steps"] << test_step
            # Only test the failure scenarios once per Ruby version
            job["steps"] << {
              "name" => "Run tests without extension",
              "run" => "./script/bundler_wrapper exec rake test:failure"
            }
            job["steps"] << example_list_upload_step(build_matrix_key(ruby["ruby"]))
            builds[build_matrix_key(ruby["ruby"])] = job
          else
            job["needs"] = build_matrix_key(ruby["ruby"])
            job["steps"] << test_step
            gem_key = build_matrix_key(ruby["ruby"], :ruby_gem => ruby_gem["gem"])
            job["steps"] << example_list_upload_step(gem_key)
            builds[gem_key] = job
          end

          # On collector-capable Rubies, additionally run the gem's
          # `-collector` gemfile (base gems + optional OpenTelemetry gems) so
          # collector-mode specs are exercised. These always depend on the
          # primary job for the Ruby version and run on Ubuntu only.
          next unless collector_ruby?(matrix, ruby_version)

          collector_gem = "#{ruby_gem["gem"]}-collector"
          collector_job = build_job(ruby_version, :ruby_gem => collector_gem)
          collector_job["env"] = matrix["env"]
            .merge("BUNDLE_GEMFILE" => "gemfiles/#{collector_gem}.gemfile")
          collector_job["needs"] = build_matrix_key(ruby["ruby"])
          collector_job["steps"] << test_step
          collector_key = build_matrix_key(ruby["ruby"], :ruby_gem => collector_gem)
          collector_job["steps"] << example_list_upload_step(collector_key)
          builds[collector_key] = collector_job
        end

        # Add build for macOS
        ruby_gem = PRIMARY_JOB_GEMSET
        runs_on = "macos-15"
        job = build_job(ruby_version, :runs_on => runs_on)
        job["env"] = matrix["env"]
          .merge("BUNDLE_GEMFILE" => "gemfiles/#{ruby_gem}.gemfile")

        job["steps"] << {
          "name" => "Run tests",
          "run" => "./script/bundler_wrapper exec rake test"
        }
        job["steps"] << {
          "name" => "Run tests without extension",
          "run" => "./script/bundler_wrapper exec rake test:failure"
        }
        macos_key = build_matrix_key(ruby["ruby"], :runs_on => runs_on)
        job["steps"] << example_list_upload_step(macos_key)
        builds[macos_key] = job
      end

      builds["spec_coverage_audit"] = spec_coverage_audit_job

      github["jobs"] = github["jobs"].merge(builds)

      job_count = github["jobs"].count
      header = "# DO NOT EDIT\n" \
        "# This is a generated file by the `rake build_matrix:github:generate` task.\n" \
        "# See `build_matrix.yml` for the build matrix.\n" \
        "# Generate this file with `rake build_matrix:github:generate`.\n" \
        "# Generated job count: #{job_count}\n"
      generated_yaml = header + YAML.dump(github)
      File.write(GITHUB_ACTION_WORKFLOW_FILE, generated_yaml)
      puts "Generated `#{GITHUB_ACTION_WORKFLOW_FILE}`"
      puts "Job count: #{job_count}"
    end

    task :validate => :generate do
      output = `git status`
      if output.include? GITHUB_ACTION_WORKFLOW_FILE
        puts "The `#{GITHUB_ACTION_WORKFLOW_FILE}` is modified. The changes were not committed."
        puts "Please run `rake build_matrix:github:generate` and commit the changes."
        exit 1
      end
    end
  end

  namespace :local do
    task :generate do
      yaml = YAML.load_file("build_matrix.yml")
      matrix = yaml["matrix"]
      defaults = matrix["defaults"]

      VERSION_MANAGERS.each do |version_manager, config|
        out = []
        out << config[:env]
        out << "rm -f .ruby-version"
        out << "echo 'Using #{version_manager}'"
        matrix["ruby"].each do |ruby|
          ruby_version = ruby["ruby"]
          out << "echo 'Switching to #{ruby_version}'"
          # rubocop:disable Layout/LineLength
          out << "#{config[:switch_command].call(ruby_version)} || { echo 'Switching Ruby failed'; exit 1; }"
          out << "ruby -v"
          out << "echo 'Compiling extension'"
          out << "./script/bundler_wrapper exec rake extension:install"
          out << "rm -f gemfiles/*.gemfile.lock"
          gemset_for_ruby(ruby, matrix).each do |gem|
            next unless included_for_ruby?(matrix, gem, ruby)

            gemfile = gem["gem"]
            out << "echo 'Bundling #{gemfile} in #{ruby_version}'"
            rubygems = gem["rubygems"] || ruby["rubygems"] || defaults["rubygems"]
            rubygems_version = "env _RUBYGEMS_VERSION=#{rubygems_version}" if rubygems
            bundler = gem["bundler"] || ruby["bundler"] || defaults["bundler"]
            bundler_version = "env _BUNDLER_VERSION=#{bundler}" if bundler
            gemfile_env = "env BUNDLE_GEMFILE=gemfiles/#{gemfile}.gemfile"
            out << "#{bundler_version} #{rubygems_version} ./script/install_deps"
            out << "#{bundler_version} #{gemfile_env} ./script/bundler_wrapper install --quiet || { echo 'Bundling failed'; exit 1; }"
            out << "echo 'Running #{gemfile} in #{ruby_version}'"
            out << "#{bundler_version} #{gemfile_env} ./script/bundler_wrapper exec rspec || { echo 'Running specs failed'; exit 1; }"

            next unless collector_ruby?(matrix, ruby_version)

            collector_env = "env BUNDLE_GEMFILE=gemfiles/#{gemfile}-collector.gemfile"
            out << "echo 'Bundling #{gemfile}-collector in #{ruby_version}'"
            out << "#{bundler_version} #{collector_env} ./script/bundler_wrapper install --quiet || { echo 'Bundling failed'; exit 1; }"
            out << "echo 'Running #{gemfile}-collector in #{ruby_version}'"
            out << "#{bundler_version} #{collector_env} ./script/bundler_wrapper exec rspec || { echo 'Running specs failed'; exit 1; }"
          end
          # rubocop:enable Layout/LineLength
          out << ""
        end
        out << "rm -f .ruby-version"
        out << "echo 'Successfully ran specs for all environments'"

        script = "bundle_and_spec_all_#{version_manager}"
        FileUtils.rm_f(script)
        File.write(script, out.join("\n"))
        File.chmod(0o775, script)
        puts "Generated #{script}"
      end
    end
  end

  def collector_ruby?(matrix, ruby_version)
    Array(matrix.dig("collector", "ruby")).include?(ruby_version)
  end

  def gemset_for_ruby(ruby, matrix)
    gems = matrix["gems"]
    if ruby["gems"]
      # Only a specific gemset for this Ruby
      selected_gems = matrix["gemsets"].fetch(ruby["gems"])
      gems.select { |g| selected_gems.include?(g["gem"]) }
    else
      # All gems for this Ruby
      gems
    end
  end

  def included_for_ruby?(matrix, gem, ruby)
    included_rubies = gem.dig("only", "ruby") || []
    excluded_rubies = gem.dig("exclude", "ruby") || []
    if included_rubies.any? && excluded_rubies.any?
      raise "Both `only` and `exclude` config options for gem `#{gem["gem"]}` are configured. " \
        "Only use one of the two config options."
    end

    if included_rubies.any?
      # If this gem only runs on these specific Ruby version
      included_rubies.each { |version| check_if_ruby_version_exists!(matrix, version) }
      true if included_rubies.include?(ruby["ruby"])
    else
      # If this gem is excluded from running on this Ruby version
      excluded_rubies.each { |version| check_if_ruby_version_exists!(matrix, version) }
      true unless excluded_rubies.include?(ruby["ruby"])
    end
  end

  def check_if_ruby_version_exists!(matrix, ruby_version)
    return if matrix["ruby"].find { |ruby| ruby["ruby"] == ruby_version }

    raise "Ruby version `#{ruby_version}` is not known by the build matrix."
  end
end

namespace :build do
  def base_gemspec
    eval(File.read("appsignal.gemspec")) # rubocop:disable Security/Eval
  end

  def modify_base_gemspec(&block)
    base_gemspec.tap(&block)
  end

  def define_build_task(task_name, base_gemspec, &block)
    Gem::PackageTask.new(base_gemspec, &block)
  rescue StandardError => e
    puts "Warning: An error occurred defining `build:#{task_name}:gem` Rake task."
    puts "This task will not be available."
    if ENV["DEBUG"]
      puts "#{e}: #{e.message}"
      puts e.backtrace
    else
      puts "For more information, run the same command with `DEBUG=true`."
    end
    puts
  end

  namespace :ruby do
    # Extension default set in `appsignal.gemspec`
    define_build_task(:ruby, base_gemspec) { |_pkg| } # rubocop:disable Lint/EmptyBlock
  end

  namespace :jruby do
    spec = modify_base_gemspec do |s|
      s.platform = "java"
      # Override extensions config with JRuby extension installer
      # Default set in `appsignal.gemspec`
      s.extensions = %w[ext/Rakefile]
      s.add_dependency "ffi"
    end

    define_build_task(:jruby, spec) { |_pkg| } # rubocop:disable Lint/EmptyBlock
  end

  desc "Build all gem versions"
  task :all => ["ruby:gem", "jruby:gem"]

  desc "Build every package in this repository"
  task :packages => :all do
    # Build the companion gem by delegating to its own Rakefile rather than
    # duplicating its build logic here. mono builds each package directly, so
    # this task is only a convenience for developers building from the root.
    #
    # Clear the Bundler environment first so the sub-build resolves against the
    # package's own Gemfile instead of inheriting this repository's
    # BUNDLE_GEMFILE. Install its dependencies first, then build it.
    Bundler.with_unbundled_env do
      Dir.chdir("packages/opentelemetry") do
        sh "bundle install"
        sh "bundle exec rake build:all"
      end
    end
  end

  desc "Clean up all gem build artifacts"
  task :clean do
    FileUtils.rm_rf File.expand_path("pkg", __dir__)
  end
end

desc "Install the AppSignal gem, extension and all possible dependencies."
task :install => "extension:install" do
  Bundler.with_clean_env do
    gems_with_gemfiles.each do |gemfile|
      system "bundle --gemfile gemfiles/#{gemfile}.gemfile"
    end
  end
end

task :spec_all_gemfiles do
  Bundler.with_clean_env do
    gems_with_gemfiles.each do |gemfile|
      puts "Running tests for #{gemfile}"
      unless system("env BUNDLE_GEMFILE=gemfiles/#{gemfile}.gemfile bundle exec rspec")
        raise "Not successful"
      end
    end
  end
end

task :console do
  require "irb"
  require "irb/completion"
  require "appsignal"

  Appsignal.configure(:console)

  ARGV.clear
  IRB.start
end

namespace :extension do
  desc "Install the AppSignal gem extension"
  task :install => :clean do
    if RUBY_PLATFORM == "java"
      system "cd ext && rake"
    else
      system "cd ext && ruby extconf.rb && make clean && make"
    end
  end

  desc "Clean the AppSignal gem extension directory of installation artifacts"
  task :clean do
    system <<-COMMAND
      cd ext &&
        rm -f appsignal.bundle \
          appsignal-agent \
          appsignal.h \
          appsignal_extension.o \
          appsignal_extension.so \
          appsignal_extension.bundle \
          install.report \
          libappsignal.* \
          appsignal.version \
          Makefile \
          mkmf.log
    COMMAND
  end
end

begin
  require "rspec/core/rake_task"
  is_jruby = defined?(RUBY_ENGINE) && RUBY_ENGINE == "jruby"
  excludes = ["spec/integration/diagnose/**/*_spec.rb"]
  excludes << "spec/lib/appsignal/extension/jruby_spec.rb" unless is_jruby
  exclude_pattern = "--exclude-pattern=#{excludes.join(",")}" if excludes.any?

  # Written alongside the human-readable output so the coverage audit can tell
  # which examples this Ruby and gemfile combination actually ran. Every CI job
  # uploads its list. Nothing else reveals that a dependency guard is false in
  # every combination, because a guarded example is then never defined at all.
  def example_list_opts(name)
    "--format json --out tmp/examples-#{name}.json"
  end

  desc "Run the AppSignal gem test suite."
  RSpec::Core::RakeTask.new :test do |t|
    t.rspec_opts = "#{exclude_pattern} --format documentation " \
      "#{example_list_opts("test")}"
  end

  namespace :test do
    RSpec::Core::RakeTask.new :rspec_failure do |t|
      t.rspec_opts = "#{exclude_pattern} --format documentation " \
        "--tag extension_installation_failure " \
        "#{example_list_opts("failure")}"
    end

    desc "Intentionally fail the extension installation"
    task :prepare_failure do
      # ENV var to make sure installation fails on purpurse
      ENV["_TEST_APPSIGNAL_EXTENSION_FAILURE"] = "true"
      # Run extension installation with intentional failure
      `rake extension:install`
    end

    desc "Run the Appsignal gem test in an extension failure scenario"
    task :failure => [:prepare_failure, :rspec_failure]
  end
rescue LoadError
  # When running rake install, there is no RSpec yet.
end

task :default => [:generate_bundle_and_spec_all, :spec_all_gemfiles]
