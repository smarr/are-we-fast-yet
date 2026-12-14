#pragma once

#include <any>
#include <cstdint>

#include "benchmark.h"

class Element final {
 private:
  const int32_t val;
  Element* const next;

 public:
  explicit Element(int32_t v, Element* n) : val(v), next(n) {}

  ~Element() {
    if (next != nullptr) {
      delete next;
    }
  }

  [[nodiscard]] int32_t sum() {
    if (next == nullptr) {
      return val;
    }
    return val + next->sum();
  }

  [[nodiscard]] int32_t length() {
    if (next == nullptr) {
      return 1;
    }
    return 1 + next->length();
  }

  [[nodiscard]] Element* getNext() const { return next; }
};

class List final : public Benchmark {
 public:
  std::any benchmark() override {
    takCount = 0;
    Element* x = makeList(15);
    Element* y = makeList(10);
    Element* z = makeList(6);

    Element* result = tak(x, y, z);
    const int32_t l = result->length() + result->sum();

    delete x;
    delete y;
    delete z;
    return l;
  }

  bool verify_result(std::any result) override {
    return 65 == std::any_cast<int32_t>(result) && 2809 == takCount;
  }

 private:
  [[nodiscard]] Element* makeList(int32_t length) const {
    if (length == 0) {
      return nullptr;
    }
    return new Element(length, makeList(length - 1));
  }

  [[nodiscard]] bool isShorterThan(Element* x, Element* y) const {
    Element const* xTail = x;
    Element const* yTail = y;

    while (yTail != nullptr) {
      if (xTail == nullptr) {
        return true;
      }
      xTail = xTail->getNext();
      yTail = yTail->getNext();
    }
    return false;
  }

  Element* tak(Element* x, Element* y, Element* z) {
    takCount += 1;
    if (isShorterThan(y, x)) {
      return tak(tak(x->getNext(), y, z), tak(y->getNext(), z, x),
                 tak(z->getNext(), x, y));
    }
    return z;
  }

  int32_t takCount{0};
};
