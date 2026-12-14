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
final class Permute extends Benchmark {
  private int count;
  private int checksum;
  private int[] v;

  @Override
  public Object benchmark() {
    count = 0;
    checksum = 0;
    v = new int[] {0, 1, 2, 3, 4, 5, 6};
    permute(7);
    return checksum;
  }

  private void permute(final int n) {
    count++;
    if (n != 1) {
      permute(n - 1);
      for (int i = n - 2; i >= 0; i--) {
        swap(n - 1, i);
        permute(n - 1);
        swap(n - 1, i);
      }
    } else {
      checksum = ((checksum * 31) + v[0]) & 65535;
    }
  }

  private void swap(final int i, final int j) {
    int tmp = v[i];
    v[i] = v[j];
    v[j] = tmp;
  }

  @Override
  public boolean verifyResult(final Object result) {
    return (int) result == 720 && count == 8660;
  }
}
