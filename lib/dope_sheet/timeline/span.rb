# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Timeline
    class Span < Data.define(:start, :length)
      def self.laid(lengths, from) = lengths.transform_values { |length| new(start: from, length:).tap { from += length } }

      def self.past(spans) = spans.values.last&.then { it.start + it.length } || 0.0
    end

    class Seconds < Data.define(:count); end
  end
end
