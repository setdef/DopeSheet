# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Dial < Data.define(:setting, :ease, :turns)
    def self.steady(setting, ease: :linear) = new(setting:, ease:, turns: [])

    def turn(to, at:, over:) = with(turns: placed(Tween.new(from: self.at(at), to:, duration: over, ease:, start: at)))

    def at(time) = latest(time)&.at(time) || setting

    private def latest(time) = turns.reverse_each.find { it.start <= time }

    private def placed(turn)
      earlier, later = turns.partition { it.start <= turn.start }
      [*earlier, turn, *later]
    end
  end
end
