# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Track
    class Step < Data.define(:eased)
      def call(value, target) = (eased < 0.5) ? value : target
    end

    class Slide < Data.define(:eased)
      def call(value, target) = value + ((target - value) * eased)
    end

    class Bend
      def initialize(bend, eased)
        @bend = bend
        @eased = eased
        @rest = 1 - eased
      end

      def call(value, target) = leaving(value) + bending + arriving(target)

      private def leaving(value) = (@rest ** 2) * value

      private def bending = 2 * @rest * @eased * @bend

      private def arriving(target) = (@eased ** 2) * target
    end
  end
end
