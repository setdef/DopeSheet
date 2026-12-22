# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Track < Data.define(:keys, :steps)
    def initialize(keys: [], steps: []) = super

    def key(time, ease: :linear, **changes) = with(keys: Key.insert(keys, keyed(time, ease, changes)))

    def hold(time) = key(time)

    def before(time) = with(keys: Key.before(keys, time))

    def from(time) = (values = at(time)) ? with(keys: Key.from(keys, time, values)) : self

    def at(time) = begun?(time) ? moving(time) || last : nil

    def last = keys.last&.values

    def start = keys.first&.time || 0.0

    def finish = keys.last&.time || 0.0

    private def keyed(time, ease, changes) = Key.new(time:, values: Key.values(last, Move.ends(changes)), ease:, moves: Move.in(changes))

    private def begun?(time) = keys.any? { it.time <= time }

    private def moving(time) = Segment.around(keys, steps, time)&.values
  end
end
