# AppSignal OpenTelemetry gem Changelog

## 5.0.9

_Published on 2026-12-23._

### Changed

- Update appsignal dependency to 5.0.9. (patch)

## 5.0.8

_Published on 2026-12-16._

### Changed

- Update appsignal dependency to 5.0.8. (patch)

## 5.0.7

_Published on 2026-10-23._

### Changed

- Update appsignal dependency to 5.0.7. (patch)

## 5.0.6

_Published on 2026-10-22._

### Changed

- Update appsignal dependency to 5.0.6. (patch)

## 5.0.5

_Published on 2026-10-14._

### Changed

- Update appsignal dependency to 5.0.5. (patch)

## 5.0.4

_Published on 2026-10-09._

### Changed

- Update appsignal dependency to 5.0.4. (patch)

## 5.0.3

_Published on 2026-10-08._

### Changed

- Update appsignal dependency to 5.0.3. (patch)

## 5.0.2

_Published on 2026-10-06._

### Changed

- Update appsignal dependency to 5.0.2. (patch)

## 5.0.1

_Published on 2026-10-02._

### Changed

- Update appsignal dependency to 5.0.1. (patch)

## 5.0.0

_Published on 2026-09-28._

### Changed

- Release the final package version. See the pre-release changelog entries for the changes in this version. (major)
- Update appsignal dependency to 5.0.0. (patch)

## 5.0.0.rc.2

_Published on 2026-09-23._

### Changed

- Update appsignal dependency to 5.0.0.rc.2. (patch)

## 5.0.0.rc.1

_Published on 2026-08-21._

### Added

- Add the `appsignal-opentelemetry` gem. It installs the OpenTelemetry gems that AppSignal needs to run in collector mode. Add it alongside `appsignal` to opt into collector mode with a single gem instead of listing each OpenTelemetry gem yourself:

  ```ruby
  gem "appsignal"
  gem "appsignal-opentelemetry"
  ```

  Collector mode requires Ruby 3.1 or newer, so this gem does too. Its version stays in lockstep with the `appsignal` gem.

  (major [9b122f6f](https://github.com/appsignal/appsignal-ruby/commit/9b122f6fcd04dba1e6d1881cac50f29325a90fe4))

### Changed

- Update appsignal dependency to 5.0.0.rc.1. (patch)
