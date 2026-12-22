# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Beat < Data.define(:length, :origin)
    def initialize(length:, origin: 0.0) = super

    def at(count) = origin + (count * length)

    def nearest(time) = at(((time - origin) / length).round)

    def within(range) = after(range.begin).take_while { range.cover?(it) }.to_a

    private def after(time) = beats(count(time)).drop_while { it < time }

    private def beats(first) = Enumerator.produce(first) { it + 1 }.lazy.map { at(it) }

    private def count(time) = ((time - origin) / length).floor
  end
end
