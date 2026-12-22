# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

Gem::Specification.new do |spec|
  spec.name = "dope_sheet"
  spec.version = "0.1.0"
  spec.authors = ["setdef"]
  spec.summary = "Timing for animation: where things are, how far each motion has gone, and which cues fall in a span, at any time"
  spec.homepage = "https://github.com/setdef/DopeSheet"
  spec.license = "AGPL-3.0-or-later"
  spec.required_ruby_version = ">= 4.0"
  spec.files = Dir["lib/**/*.rb", "sig/**/*.rbs", "README.md", "CHANGELOG.md", "LICENSES/{AGPL-3.0-or-later,CC-BY-SA-4.0}.txt"]
  spec.metadata["rubygems_mfa_required"] = "true"
end
