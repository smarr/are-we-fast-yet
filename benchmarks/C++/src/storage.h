#pragma once

#include <any>
#include <cstddef>
#include <cstdint>

#include "benchmark.h"
#include "som/random.h"

class ArrayTree final {
 public:
  ArrayTree* children{nullptr};

  ArrayTree() = default;
  ~ArrayTree() { delete[] children; }
};

class Storage final : public Benchmark {
 private:
  int32_t count{0};

 public:
  Storage() = default;

  std::any benchmark() override {
    Random random;

    count = 0;
    ArrayTree const* result = build_tree_depth(7, random);
    delete[] result;

    return count;
  }

  bool verify_result(std::any result) override {
    return 5461 == std::any_cast<int32_t>(result);
  }

 private:
  ArrayTree* build_tree_depth(int32_t depth, Random& random) {
    count += 1;
    if (depth == 1) {
      return new ArrayTree[(random.next() % 10) + 1];
    }

    auto* arr = new ArrayTree[4];
    for (size_t i = 0; i < 4; i += 1) {
      arr[i].children = build_tree_depth(depth - 1, random);
    }
    return arr;
  }
};
