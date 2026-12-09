/* This code is based on the SOM class library.
 *
 * Copyright (c) 2001-2016 see AUTHORS.md file
 *
 * Permission is hereby granted, free of charge, to any person obtaining a copy
 * of this software and associated documentation files (the 'Software'), to deal
 * in the Software without restriction, including without limitation the rights
 * to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
 * copies of the Software, and to permit persons to whom the Software is
 * furnished to do so, subject to the following conditions:
 *
 * The above copyright notice and this permission notice shall be included in
 * all copies or substantial portions of the Software.
 *
 * THE SOFTWARE IS PROVIDED 'AS IS', WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
 * IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
 * FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
 * AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
 * LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
 * OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN
 * THE SOFTWARE.
 */

import 'benchmark.dart';

final class _TowersDisk {
  final int size;
  _TowersDisk? next;

  _TowersDisk(this.size);
}

final class Towers extends Benchmark {
  List<_TowersDisk?> _piles = List<_TowersDisk?>.empty();
  int _movesDone = 0;

  void _pushDisk(_TowersDisk disk, int pile) {
    final top = _piles[pile];
    if (top != null && (disk.size >= top.size)) {
      throw Exception('Cannot put a big disk on a smaller one');
    }

    disk.next = top;
    _piles[pile] = disk;
  }

  _TowersDisk _popDiskFrom(int pile) {
    final top = _piles[pile];
    if (top == null) {
      throw Exception('Attempting to remove a disk from an empty pile');
    }

    _piles[pile] = top.next;
    top.next = null;
    return top;
  }

  void _moveTopDisk(int fromPile, int toPile) {
    _pushDisk(_popDiskFrom(fromPile), toPile);
    _movesDone++;
  }

  void _buildTowerAt(int pile, int disks) {
    for (var i = disks; i >= 0; i--) {
      _pushDisk(_TowersDisk(i), pile);
    }
  }

  void _moveDisks(int disks, int fromPile, int toPile) {
    if (disks == 1) {
      _moveTopDisk(fromPile, toPile);
    } else {
      final otherPile = (3 - fromPile) - toPile;
      _moveDisks(disks - 1, fromPile, otherPile);
      _moveTopDisk(fromPile, toPile);
      _moveDisks(disks - 1, otherPile, toPile);
    }
  }

  @override
  Object benchmark() {
    _piles = List<_TowersDisk?>.filled(3, null);
    _buildTowerAt(0, 13);
    _movesDone = 0;
    _moveDisks(13, 0, 1);
    return _movesDone;
  }

  @override
  bool verifyResult(Object result) {
    return 8191 == result as int;
  }
}
