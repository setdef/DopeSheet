# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Tween < Data.define(:from, :to, :duration, :ease, :start)
    def initialize(from:, to:, duration:, ease: :linear, start: 0.0) = super

    def at(time) = from + travel(progress(time))

    def progress(time) = duration.positive? ? eased(time) : 1.0

    def done?(time) = time - start >= duration

    private def travel(share) = (to - from) * share

    private def eased(time) = Ease.call(ease, (time - start) / duration)
  end
end
