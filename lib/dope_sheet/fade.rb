# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module DopeSheet
  class Fade < Data.define(:start, :finish, :fade_in, :fade_out)
    class In < Data.define(:start, :length)
      def at(time) = length.positive? ? share(time) : cut(time)

      private def share(time) = ((time - start) / length).clamp(0.0, 1.0)

      private def cut(time) = (time >= start) ? 1.0 : 0.0
    end

    class Out < Data.define(:finish, :length)
      def at(time) = length.positive? ? share(time) : cut(time)

      private def share(time) = ((finish - time) / length).clamp(0.0, 1.0)

      private def cut(time) = (time < finish) ? 1.0 : 0.0
    end

    def initialize(start:, finish: Float::INFINITY, fade_in: 0.0, fade_out: 0.0) = super

    def at(time) = [rise.at(time), fall.at(time)].min

    private def rise = In.new(start, fade_in)

    private def fall = Out.new(finish, fade_out)
  end
end
