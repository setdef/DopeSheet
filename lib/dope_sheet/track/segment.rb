# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Track
    class Segment
      def self.around(keys, steps, time) = (pair = keys.each_cons(2).find { it.fetch(1).time > time }) && new(pair, steps, time)

      def initialize(pair, steps, time)
        @from = pair.fetch(0)
        @to = pair.fetch(1)
        @steps = steps
        @progress = (time - @from.time) / span
      end

      def span = @to.time - @from.time

      def values = @from.values.to_h { |name, value| [name, way(name).call(value, @to.values.fetch(name))] }

      private def way(name) = @steps.include?(name) ? Step.new(main) : move(name)

      private def move(name) = (bend = @to.bend(name)) ? Bend.new(bend, main) : Slide.new(eased(@to.curve(name)))

      private def main = eased(@to.ease)

      private def eased(curve) = Ease.call(curve, @progress)
    end
  end
end
