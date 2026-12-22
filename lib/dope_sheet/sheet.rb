# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Cue < Data.define(:time, :name, :details)
    def initialize(time:, name:, details: {}) = super
  end

  class Sheet < Data.define(:parts, :cues, :beat)
    def initialize(parts: {}, cues: [], beat: nil) = super

    def put(name, part) = with(parts: parts.merge(name => part))

    def [](name) = parts.fetch(name)

    def at(time) = parts.transform_values { it.at(time) }

    def cue(time, name, **details)
      earlier, later = cues.partition { it.time <= time }
      with(cues: [*earlier, Cue.new(time:, name:, details:), *later])
    end

    def cues_in(range) = cues.select { range.cover?(it.time) }
  end
end
