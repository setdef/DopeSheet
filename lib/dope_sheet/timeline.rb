# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Timeline < Data.define(:spans, :finish)
    def self.of(**lengths) = (spans = Span.laid(lengths, 0.0)) && new(spans:, finish: Span.past(spans))

    def self.sharing(holds, from:, to:) = new(spans: Span.laid(Shares.new(holds:, from:, to:).lengths, from), finish: to)

    def [](name) = spans.fetch(name)

    def start_of(name) = self[name].start

    def end_of(name) = start_after(position(name)) || finish

    def at(time) = (name = current(time)) && [name, (time - start_of(name)).round(6)]

    private def start_after(position) = spans.values.fetch(position + 1, nil)&.start

    private def position(name) = spans.keys.index(name) || raise(KeyError, "no span #{name.inspect}")

    private def current(time) = spans.keys.reverse_each.find { start_of(it) <= time }
  end
end
