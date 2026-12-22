# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Timeline
    class Shares < Data.define(:holds, :from, :to)
      def lengths = holds.transform_values { it.is_a?(Seconds) ? it.count : it * pace }

      private def pace = left.fdiv(shared)

      private def left = to - from - fixed

      private def fixed = holds.values.sum { it.is_a?(Seconds) ? it.count : 0 }

      private def shared = holds.values.grep_v(Seconds).sum
    end
  end
end
