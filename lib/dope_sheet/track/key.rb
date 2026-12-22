# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Track
    class Move < Data.define(:to, :ease, :bend)
      def initialize(to:, ease: nil, bend: nil) = super

      def self.in(changes) = changes.select { |_, change| change.is_a?(Move) } #: Hash[Symbol, Move]

      def self.ends(changes) = changes.transform_values { it.is_a?(Move) ? it.to : it }
    end

    class Key < Data.define(:time, :values, :ease, :moves)
      def self.values(last, changes) = last ? last.merge(changes.each_key { last.fetch(it) }) : changes

      def self.from(keys, time, values) = [*before(keys, time), new(time:, values:, ease: :linear, moves: {})]

      def self.before(keys, time) = keys.reject { it.time >= time }

      def self.insert(keys, key)
        earlier, later = keys.partition { it.time <= key.time }
        [*earlier, key, *later]
      end

      def curve(name) = moves[name]&.ease || ease

      def bend(name) = moves[name]&.bend
    end
  end
end
