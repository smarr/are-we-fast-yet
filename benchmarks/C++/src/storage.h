#pragma once

#include <any>
#include <cstddef>
#include <cstdint>
#include <new>

#include "benchmark.h"
#include "som/random.h"

// ArrayTree encodes a length and array of children in a single allocation
// to be similar to the other languages.
class alignas(void*) ArrayTree final {
 public:
  const int32_t length;

  static ArrayTree* create(int32_t length) {
    auto* memory = static_cast<char*>(
        ::operator new(sizeof(ArrayTree) +
                       (static_cast<size_t>(length) * sizeof(ArrayTree*))));
    new (memory + sizeof(ArrayTree)) ArrayTree* [length] {};
    return new (memory) ArrayTree(length);
  }

  static void destroy(ArrayTree* tree) {
    if (tree == nullptr) {
      return;
    }
    for (int32_t i = 0; i < tree->length; i += 1) {
      destroy(tree->children()[i]);
    }
    tree->~ArrayTree();
    ::operator delete(tree);
  }

  ArrayTree** children() {
    // NOLINTNEXTLINE(cppcoreguidelines-pro-type-reinterpret-cast)
    return reinterpret_cast<ArrayTree**>(this + 1);
  }

 private:
  explicit ArrayTree(int32_t length) : length(length) {}
};

class Storage final : public Benchmark {
 private:
  int32_t count{0};
  int32_t leaf_sum{0};

 public:
  Storage() = default;

  std::any benchmark() override {
    Random random;

    count = 0;
    leaf_sum = 0;
    ArrayTree* result = build_tree_depth(7, random);
    ArrayTree::destroy(result);

    return leaf_sum;
  }

  bool verify_result(std::any result) override {
    return 22420 == std::any_cast<int32_t>(result) && 5461 == count;
  }

 private:
  ArrayTree* build_tree_depth(int32_t depth, Random& random) {
    count += 1;
    if (depth == 1) {
      auto* leaf = ArrayTree::create((random.next() % 10) + 1);
      leaf_sum += leaf->length;
      return leaf;
    }

    auto* arr = ArrayTree::create(4);
    for (int32_t i = 0; i < 4; i += 1) {
      arr->children()[i] = build_tree_depth(depth - 1, random);
    }
    return arr;
  }
};
