# This code is derived from the SOM benchmarks, see AUTHORS.md file.
#
# Copyright (c) 2015-2016 Stefan Marr <git@stefan-marr.de>
#
# Permission is hereby granted, free of charge, to any person obtaining a copy
# of this software and associated documentation files (the 'Software'), to deal
# in the Software without restriction, including without limitation the rights
# to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
# copies of the Software, and to permit persons to whom the Software is
# furnished to do so, subject to the following conditions:
#
# The above copyright notice and this permission notice shall be included in
# all copies or substantial portions of the Software.
#
# THE SOFTWARE IS PROVIDED 'AS IS', WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
# IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
# FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
# AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
# LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
# OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN
# THE SOFTWARE.

require "./benchmark"
require "./som"

class TowersDisk
  property :next
  getter :size

  @next : TowersDisk?

  def initialize(size : Int32)
    @size = size
    @next = nil
  end

  def pile_size
    unless @next
      1
    else
      1 + @next.not_nil!.pile_size
    end
  end
end

class Towers < Benchmark
  def initialize
    @piles = nil
    @moves_done = 0
  end

  def benchmark
    @piles = Array(TowersDisk?).new(3, nil)
    build_tower_at(0, 13)
    @moves_done = 0
    move_disks(13, 0, 1)
    @moves_done
  end

  def verify_result(result)
    piles = @piles.not_nil!
    result == 8191 &&
      !piles[0] &&
      piles[1] &&
      piles[1].not_nil!.pile_size == 13 &&
      !piles[2]
  end

  private def push_disk(disk, pile)
    top = @piles.not_nil![pile]
    if top && disk.size >= top.size
      raise "Cannot put a big disk on a smaller one"
    end

    disk.next = top
    @piles.not_nil![pile] = disk
  end

  private def pop_disk_from(pile)
    top = @piles.not_nil![pile]
    unless top
      raise "Attempting to remove a disk from an empty pile"
    end

    @piles.not_nil![pile] = top.next
    top.next = nil
    top
  end

  private def move_top_disk(from_pile, to_pile)
    push_disk(pop_disk_from(from_pile), to_pile)
    @moves_done += 1
  end

  private def build_tower_at(pile, disks)
    disks.downto(1) { |i|
      push_disk(TowersDisk.new(i), pile)
    }
  end

  private def move_disks(disks, from_pile, to_pile)
    if disks == 1
      move_top_disk(from_pile, to_pile)
    else
      other_pile = (3 - from_pile) - to_pile
      move_disks(disks - 1, from_pile, other_pile)
      move_top_disk(from_pile, to_pile)
      move_disks(disks - 1, other_pile, to_pile)
    end
  end
end
