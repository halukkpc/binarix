void main() {
  bool checkTriple(int bits, int filledMask, int fullMask) {
    final window = filledMask & (filledMask >> 1) & (filledMask >> 2);
    if (window == 0) { return false; }
    if (bits & (bits >> 1) & (bits >> 2) & window != 0) { return true; }
    final inv = (~bits) & filledMask & fullMask;
    if (inv & (inv >> 1) & (inv >> 2) & window != 0) { return true; }
    return false;
  }

  const int fullMask = 1023; // 10x10

  // Test 1: Empty board           → Expect false
  checkTriple(0, 0, fullMask);

  // Test 2: Triple 1s at start (0, 1, 2) → Expect true
  checkTriple(7, 7, fullMask);

  // Test 3: Triple 0s at start (0, 1, 2) → Expect true
  checkTriple(0, 7, fullMask);

  // Test 4: Mixed bits no triple  → Expect false
  checkTriple(6, 7, fullMask);

  // Test 5: Triple 1s in middle   → Expect true
  checkTriple(0x1C, 0x1C, fullMask);
}
