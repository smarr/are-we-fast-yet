#pragma once

#include <any>
#include <array>
#include <cstdint>

#include "benchmark.h"

class Queens final : public Benchmark {
 private:
  std::array<bool, 16>* free_maxs{nullptr};
  std::array<bool, 8>* free_rows{nullptr};
  std::array<bool, 16>* free_mins{nullptr};
  std::array<int32_t, 8>* queen_rows{nullptr};
  int32_t count{0};
  int32_t checksum{0};

  bool queens() {
    free_rows = new std::array<bool, 8>;
    free_rows->fill(true);
    free_maxs = new std::array<bool, 16>;
    free_maxs->fill(true);
    free_mins = new std::array<bool, 16>;
    free_mins->fill(true);
    queen_rows = new std::array<int32_t, 8>;
    queen_rows->fill(-1);

    const bool result = place_queen(0);
    checksum =
        ((((checksum * 31) + queen_rows->at(0)) * 31) + queen_rows->at(7)) &
        65535;

    delete free_rows;
    delete free_maxs;
    delete free_mins;
    delete queen_rows;

    return result;
  }

  bool place_queen(int32_t c) {
    count += 1;
    for (int32_t r = 0; r < 8; r += 1) {
      if (get_row_column(r, c)) {
        queen_rows->at(r) = c;
        set_row_column(r, c, false);

        if (c == 7) {
          return true;
        }

        if (place_queen(c + 1)) {
          return true;
        }
        set_row_column(r, c, true);
      }
    }
    return false;
  }

  bool get_row_column(int32_t r, int32_t c) {
    return free_rows->at(r) && free_maxs->at(c + r) && free_mins->at(c - r + 7);
  }

  void set_row_column(int32_t r, int32_t c, bool v) {
    free_rows->at(r) = v;
    free_maxs->at(c + r) = v;
    free_mins->at(c - r + 7) = v;
  }

 public:
  std::any benchmark() override {
    count = 0;
    checksum = 0;
    bool result = true;
    for (int32_t i = 0; i < 10; i += 1) {
      result = result && queens();
    }
    return result;
  }

  bool verify_result(std::any result) override {
    return std::any_cast<bool>(result) && 1130 == count && 20884 == checksum;
  }
};
