#pragma once

#include <any>
#include <array>
#include <cstdint>

#include "benchmark.h"

class Permute final : public Benchmark {
 private:
  int32_t count{0};
  int32_t checksum{0};
  std::array<int32_t, 7>* v{nullptr};

  void permute(int32_t n) {
    count += 1;
    if (n != 1) {
      permute(n - 1);
      for (int32_t i = n - 2; i >= 0; i -= 1) {
        swap(n - 1, i);
        permute(n - 1);
        swap(n - 1, i);
      }
    } else {
      checksum = ((checksum * 31) + v->at(0)) & 65535;
    }
  }

  void swap(int32_t i, int32_t j) noexcept {
    const int32_t tmp = v->at(i);
    v->at(i) = v->at(j);
    v->at(j) = tmp;
  }

 public:
  std::any benchmark() override {
    count = 0;
    checksum = 0;
    v = new std::array<int32_t, 7>{0, 1, 2, 3, 4, 5, 6};
    permute(7);
    delete v;
    return checksum;
  }

  bool verify_result(std::any result) override {
    return 720 == std::any_cast<int32_t>(result) && 8660 == count;
  }
};
