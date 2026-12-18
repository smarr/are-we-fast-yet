# This code is based on the SOM class library.
#
# Copyright (c) 2001-2021 see AUTHORS.md file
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
import sys

from time import perf_counter_ns

from bounce import Bounce
from cd import CD
from deltablue import DeltaBlue
from havlak import Havlak
from awfy_json import Json
from list import List
from mandelbrot import Mandelbrot
from nbody import NBody
from permute import Permute
from queens import Queens
from richards import Richards
from sieve import Sieve
from storage import Storage
from towers import Towers


def _get_suite_from_name(name):
    if name == "Bounce":
        return Bounce
    if name == "CD":
        return CD
    if name == "DeltaBlue":
        return DeltaBlue
    if name == "Havlak":
        return Havlak
    if name == "Json":
        return Json
    if name == "List":
        return List
    if name == "Mandelbrot":
        return Mandelbrot
    if name == "NBody":
        return NBody
    if name == "Permute":
        return Permute
    if name == "Queens":
        return Queens
    if name == "Richards":
        return Richards
    if name == "Sieve":
        return Sieve
    if name == "Storage":
        return Storage
    if name == "Towers":
        return Towers
    raise Exception("No benchmark found with name: " + name)


class Run:
    def __init__(self, name):
        self._name = name
        self._benchmark_suite = _get_suite_from_name(name)
        self._total = 0
        self.num_iterations = 1
        self.inner_iterations = 1

    def run_benchmark(self):
        print("Starting " + self._name + " benchmark ...")

        self._do_runs(self._benchmark_suite())
        self._report_benchmark()
        print()

    def measure(self, bench):
        start_time = perf_counter_ns()
        if not bench.inner_benchmark_loop(self.inner_iterations):
            raise Exception("Benchmark failed with incorrect result")

        end_time = perf_counter_ns()
        run_time = (end_time - start_time) // 1000

        self._print_result(run_time)

        self._total += run_time

    def _do_runs(self, bench):
        for _ in range(self.num_iterations):
            self.measure(bench)

    def _report_benchmark(self):
        print(
            self._name
            + ": iterations="
            + str(self.num_iterations)
            + " average: "
            + str(round(self._total / self.num_iterations))
            + "us total: "
            + str(self._total)
            + "us\n"
        )

    def _print_result(self, run_time):
        print(self._name + ": iterations=1 runtime: " + str(run_time) + "us")

    def print_total(self):
        print("Total Runtime: " + str(self._total) + "us")

def process_arguments(args):
    new_run = Run(args[1])

    if len(args) > 2:
        new_run.num_iterations = int(args[2])
        if len(args) > 3:
            new_run.inner_iterations = int(args[3])

    return new_run


def print_usage():
    print("./harness.py [benchmark] [num-iterations [inner-iter]]")
    print()
    print("  benchmark      - benchmark class name ")
    print("  num-iterations - number of times to execute benchmark, default: 1")
    print(
        "  inner-iter     - number of times the benchmark is executed in an inner loop, "
    )
    print("                   which is measured in total, default: 1")


if __name__ == "__main__":
    if len(sys.argv) < 2:
        print_usage()
        sys.exit(1)

    run = process_arguments(sys.argv)
    run.run_benchmark()
    run.print_total()
