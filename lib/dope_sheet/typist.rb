# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Typist < Data.define(:per_second, :seed)
    # Park and Miller's minimal standard generator, whose numbers are the
    # same on every system and in every version of Ruby.
    MODULUS = 2_147_483_647
    MULTIPLIER = 16_807
    private_constant :MODULUS, :MULTIPLIER

    def self.stretch(seed) = 0.6 + (0.8 * seed / MODULUS.to_f)

    def self.running(at, gaps) = gaps.reduce([at]) { |times, gap| times << (times.last + gap) }

    def type(string, at:) = Typing.new(string:, times: keys(at, string.length))

    private def keys(at, count) = Typist.running(at, gaps(count)).first(count)

    private def gaps(count) = seeds.first(count).map { Typist.stretch(it) / per_second }

    private def seeds = Enumerator.produce(seed * MULTIPLIER % MODULUS) { it * MULTIPLIER % MODULUS }
  end

  class Typing < Data.define(:string, :times)
    def count_at(time) = times.count { it <= time }

    def shown_at(time) = string.chars.first(count_at(time)).join
  end
end
