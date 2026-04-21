import 'dart:typed_data';

/// Takuzu board using two parallel bit masks per row and column.
/// All rule checks are O(1) thanks to bitwise operations.
class TakuzuBoard {
  final int size;
  final Uint32List _rows;
  final Uint32List _filled;
  final Uint32List _cols;
  final Uint32List _colsFilled;
  final int _fullMask;

  /// Creates an empty board of the given [size] (must be even, 4‑14).
  TakuzuBoard(this.size)
      : assert(size >= 4 && size <= 14 && size.isEven,
            'Size must be even and between 4 and 14.'),
        _rows = Uint32List(size),
        _filled = Uint32List(size),
        _cols = Uint32List(size),
        _colsFilled = Uint32List(size),
        _fullMask = (1 << size) - 1;

  /// Deep copy constructor (used in backtracking).
  TakuzuBoard.from(TakuzuBoard src)
      : size = src.size,
        _fullMask = src._fullMask,
        _rows = Uint32List.fromList(src._rows),
        _filled = Uint32List.fromList(src._filled),
        _cols = Uint32List.fromList(src._cols),
        _colsFilled = Uint32List.fromList(src._colsFilled);

  int get(int row, int col) {
    if ((_filled[row] & (1 << col)) == 0) return -1;
    return (_rows[row] >> col) & 1;
  }

  void set(int row, int col, int val) {
    assert(val == 0 || val == 1);
    _filled[row] |= 1 << col;
    if (val == 1) {
      _rows[row] |= 1 << col;
    } else {
      _rows[row] &= ~(1 << col);
    }
    _colsFilled[col] |= 1 << row;
    if (val == 1) {
      _cols[col] |= 1 << row;
    } else {
      _cols[col] &= ~(1 << row);
    }
  }

  void clear(int row, int col) {
    _filled[row] &= ~(1 << col);
    _rows[row] &= ~(1 << col);
    _colsFilled[col] &= ~(1 << row);
    _cols[col] &= ~(1 << row);
  }

  int rowBits(int row) => _rows[row];
  int rowFilled(int row) => _filled[row];
  int colBits(int col) => _cols[col];
  int colFilled(int col) => _colsFilled[col];

  int rowOnesCount(int row) => _rows[row].popCount;
  int rowFilledCount(int row) => _filled[row].popCount;
  int colOnesCount(int col) => _cols[col].popCount;
  int colFilledCount(int col) => _colsFilled[col].popCount;

  bool _hasTriple(int bits, int filledMask) {
    final window = filledMask & (filledMask >> 1) & (filledMask >> 2);
    if (window == 0) return false;
    if (bits & (bits >> 1) & (bits >> 2) & window != 0) return true;
    final inv = (~bits) & filledMask & _fullMask;
    if (inv & (inv >> 1) & (inv >> 2) & window != 0) return true;
    return false;
  }

  bool rowHasTriple(int row) => _hasTriple(_rows[row], _filled[row]);
  bool colHasTriple(int col) => _hasTriple(_cols[col], _colsFilled[col]);

  bool rowBalanced(int row) {
    if (_filled[row] != _fullMask) return true;
    return _rows[row].popCount == size ~/ 2;
  }

  bool colBalanced(int col) {
    if (_colsFilled[col] != _fullMask) return true;
    return _cols[col].popCount == size ~/ 2;
  }

  bool hasRowDuplicates() {
    for (int i = 0; i < size; i++) {
      if (_filled[i] == _fullMask) {
        for (int j = i + 1; j < size; j++) {
          if (_filled[j] == _fullMask && _rows[i] == _rows[j]) return true;
        }
      }
    }
    return false;
  }

  bool hasColDuplicates() {
    for (int i = 0; i < size; i++) {
      if (_colsFilled[i] == _fullMask) {
        for (int j = i + 1; j < size; j++) {
          if (_colsFilled[j] == _fullMask && _cols[i] == _cols[j]) return true;
        }
      }
    }
    return false;
  }

  bool isValid() {
    for (int i = 0; i < size; i++) {
      if (rowHasTriple(i) || colHasTriple(i)) return false;
      if (!rowBalanced(i) || !colBalanced(i)) return false;
    }
    return !hasRowDuplicates() && !hasColDuplicates();
  }

  bool get isFull => _filled.every((f) => f == _fullMask);
  bool get isSolved => isFull && isValid();

  @override
  String toString() {
    final buf = StringBuffer();
    for (int r = 0; r < size; r++) {
      for (int c = 0; c < size; c++) {
        final v = get(r, c);
        buf.write(v == -1 ? '.' : v);
        if (c < size - 1) buf.write(' ');
      }
      if (r < size - 1) buf.writeln();
    }
    return buf.toString();
  }
}

extension _PopCount on int {
  int get popCount {
    int i = this;
    i = i - ((i >> 1) & 0x55555555);
    i = (i & 0x33333333) + ((i >> 2) & 0x33333333);
    return ((((i + (i >> 4)) & 0x0F0F0F0F) * 0x01010101) >> 24) & 0xFF;
  }
}