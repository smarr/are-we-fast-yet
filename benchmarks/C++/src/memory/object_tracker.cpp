#include "object_tracker.h"

#include <vector>

std::vector<TrackedObject*> ObjectTracker::trackedObjects{};

void ObjectTracker::releaseAll() {
  for (const auto* const obj : trackedObjects) {
    delete obj;
  }
  trackedObjects.clear();
}
