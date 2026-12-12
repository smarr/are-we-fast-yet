// @ts-check
// This code is derived from the SOM benchmarks, see AUTHORS.md file.
//
// Copyright (c) 2015-2016 Stefan Marr <git@stefan-marr.de>
//
// Permission is hereby granted, free of charge, to any person obtaining a copy
// of this software and associated documentation files (the 'Software'), to deal
// in the Software without restriction, including without limitation the rights
// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
// copies of the Software, and to permit persons to whom the Software is
// furnished to do so, subject to the following conditions:
//
// The above copyright notice and this permission notice shall be included in
// all copies or substantial portions of the Software.
//
// THE SOFTWARE IS PROVIDED 'AS IS', WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN
// THE SOFTWARE.

const { Benchmark } = require('./benchmark');

class Element {
  constructor(v, n) {
    this.val = v;
    this.next = n;
  }

  sum() {
    if (this.next === null) {
      return this.val;
    }
    return this.val + this.next.sum();
  }

  length() {
    if (this.next === null) {
      return 1;
    }
    return 1 + this.next.length();
  }
}

class List extends Benchmark {
  constructor() {
    super();
    this.takCount = 0;
  }

  benchmark() {
    this.takCount = 0;
    const result = this.tak(
      this.makeList(15),
      this.makeList(10),
      this.makeList(6)
    );
    return result.length() + result.sum();
  }

  makeList(length) {
    if (length === 0) {
      return null;
    }
    return new Element(length, this.makeList(length - 1));
  }

  isShorterThan(x, y) {
    let xTail = x;
    let yTail = y;

    while (yTail !== null) {
      if (xTail === null) {
        return true;
      }
      xTail = xTail.next;
      yTail = yTail.next;
    }
    return false;
  }

  tak(x, y, z) {
    this.takCount += 1;
    if (this.isShorterThan(y, x)) {
      return this.tak(
        this.tak(x.next, y, z),
        this.tak(y.next, z, x),
        this.tak(z.next, x, y)
      );
    }
    return z;
  }

  verifyResult(result) {
    return 65 === result && 2809 === this.takCount;
  }
}

exports.newInstance = () => new List();
