# frozen_string_literal: true

require_relative "lib/atv/version"

Gem::Specification.new do |spec|
  spec.name = "atv"
  spec.version = Atv::VERSION
  spec.authors = ["Kelly Felkins"]
  spec.email = ["kelly@restlater.com"]

  spec.summary = "Read ASCII table values"
  spec.description = "Read data from an ASCII table into CSV rows."
  spec.homepage = "https://github.com/kellyfelkins/atv"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.1"

  spec.metadata = {
    "bug_tracker_uri" => "https://github.com/kellyfelkins/atv/issues",
    "homepage_uri" => spec.homepage,
    "rubygems_mfa_required" => "true",
    "source_code_uri" => spec.homepage
  }

  spec.files = Dir["lib/**/*.rb", "LICENSE.txt", "README.md"]
  spec.require_paths = ["lib"]

  spec.add_dependency "csv", ">= 3.0", "< 4.0"

  spec.add_development_dependency "minitest", ">= 5.16", "< 7"
  spec.add_development_dependency "rake", ">= 13.0", "< 14"
end
