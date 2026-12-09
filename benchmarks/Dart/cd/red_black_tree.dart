final class RedBlackTree<K extends Comparable<K>, V extends Object> {
  _Node<K, V>? _root;

  V? put(K key, V value) {
    final insertionResult = _treeInsert(key, value);
    if (!insertionResult.isNewEntry) {
      return insertionResult.oldValue;
    }
    var x = insertionResult.newNode!;

    while (x != _root && x.parent!.color == _Color.red) {
      if (x.parent == x.parent!.parent!.left) {
        final y = x.parent!.parent!.right;
        if (y != null && y.color == _Color.red) {
          // Case 1
          x.parent!.color = _Color.black;
          y.color = _Color.black;
          x.parent!.parent!.color = _Color.red;
          x = x.parent!.parent!;
        } else {
          if (x == x.parent!.right) {
            // Case 2
            x = x.parent!;
            _leftRotate(x);
          }
          // Case 3
          x.parent!.color = _Color.black;
          x.parent!.parent!.color = _Color.red;
          _rightRotate(x.parent!.parent!);
        }
      } else {
        // Same as "then" clause with "right" and "left" exchanged.
        final y = x.parent!.parent!.left;
        if (y != null && y.color == _Color.red) {
          // Case 1
          x.parent!.color = _Color.black;
          y.color = _Color.black;
          x.parent!.parent!.color = _Color.red;
          x = x.parent!.parent!;
        } else {
          if (x == x.parent!.left) {
            // Case 2
            x = x.parent!;
            _rightRotate(x);
          }
          // Case 3
          x.parent!.color = _Color.black;
          x.parent!.parent!.color = _Color.red;
          _leftRotate(x.parent!.parent!);
        }
      }
    }

    _root!.color = _Color.black;
    return null;
  }

  V? remove(K key) {
    final z = _findNode(key);
    if (z == null) {
      return null;
    }

    // Y is the node to be unlinked from the tree.
    _Node<K, V> y;
    if (z.left == null || z.right == null) {
      y = z;
    } else {
      y = z.successor()!;
    }

    // Y is guaranteed to be non-null at this point.
    _Node<K, V>? x;
    if (y.left != null) {
      x = y.left;
    } else {
      x = y.right;
    }

    // X is the child of y which might potentially replace y in the tree. X
    // might be null at this point.
    _Node<K, V>? xParent;
    if (x != null) {
      x.parent = y.parent;
      xParent = x.parent;
    } else {
      xParent = y.parent;
    }
    if (y.parent == null) {
      _root = x;
    } else {
      if (y == y.parent!.left) {
        y.parent!.left = x;
      } else {
        y.parent!.right = x;
      }
    }

    if (y != z) {
      if (y.color == _Color.black) {
        _removeFixup(x, xParent);
      }

      y.parent = z.parent;
      y.color = z.color;
      y.left = z.left;
      y.right = z.right;

      if (z.left != null) {
        z.left!.parent = y;
      }
      if (z.right != null) {
        z.right!.parent = y;
      }
      if (z.parent != null) {
        if (z.parent!.left == z) {
          z.parent!.left = y;
        } else {
          z.parent!.right = y;
        }
      } else {
        _root = y;
      }
    } else if (y.color == _Color.black) {
      _removeFixup(x, xParent);
    }

    return z.value;
  }

  V? get(K key) {
    final node = _findNode(key);
    if (node == null) {
      return null;
    }
    return node.value;
  }

  void forEach(void Function(Entry<K, V>) fn) {
    final root = _root;
    if (root == null) {
      return;
    }
    _Node<K, V>? current = _treeMinimum(root);
    while (current != null) {
      fn(Entry<K, V>(current.key, current.value));
      current = current.successor();
    }
  }

  _Node<K, V>? _findNode(K key) {
    var current = _root;
    while (current != null) {
      final comparisonResult = key.compareTo(current.key);
      if (comparisonResult == 0) {
        return current;
      }
      if (comparisonResult < 0) {
        current = current.left;
      } else {
        current = current.right;
      }
    }
    return null;
  }

  _InsertResult<K, V> _treeInsert(K key, V value) {
    _Node<K, V>? y;
    var x = _root;

    while (x != null) {
      y = x;
      final comparisonResult = key.compareTo(x.key);
      if (comparisonResult < 0) {
        x = x.left;
      } else if (comparisonResult > 0) {
        x = x.right;
      } else {
        final oldValue = x.value;
        x.value = value;
        return _InsertResult<K, V>(false, null, oldValue);
      }
    }

    final z = _Node<K, V>(key, value);
    z.parent = y;
    if (y == null) {
      _root = z;
    } else {
      if (key.compareTo(y.key) < 0) {
        y.left = z;
      } else {
        y.right = z;
      }
    }
    return _InsertResult<K, V>(true, z, null);
  }

  _Node<K, V> _leftRotate(_Node<K, V> x) {
    final y = x.right!;

    // Turn y's left subtree into x's right subtree.
    x.right = y.left;
    if (y.left != null) {
      y.left!.parent = x;
    }

    // Link x's parent to y.
    y.parent = x.parent;
    if (x.parent == null) {
      _root = y;
    } else {
      if (x == x.parent!.left) {
        x.parent!.left = y;
      } else {
        x.parent!.right = y;
      }
    }

    // Put x on y's left.
    y.left = x;
    x.parent = y;

    return y;
  }

  _Node<K, V> _rightRotate(_Node<K, V> y) {
    final x = y.left!;

    // Turn x's right subtree into y's left subtree.
    y.left = x.right;
    if (x.right != null) {
      x.right!.parent = y;
    }

    // Link y's parent to x;
    x.parent = y.parent;
    if (y.parent == null) {
      _root = x;
    } else {
      if (y == y.parent!.left) {
        y.parent!.left = x;
      } else {
        y.parent!.right = x;
      }
    }

    x.right = y;
    y.parent = x;

    return x;
  }

  void _removeFixup(_Node<K, V>? x, _Node<K, V>? xParent) {
    while (x != _root && (x == null || x.color == _Color.black)) {
      if (x == xParent!.left) {
        // Note: the text points out that w cannot be null. The reason is not
        // obvious from simply looking at the code; it comes about from the
        // properties of the red-black tree.
        var w = xParent.right!;
        if (w.color == _Color.red) {
          // Case 1
          w.color = _Color.black;
          xParent.color = _Color.red;
          _leftRotate(xParent);
          w = xParent.right!;
        }
        if ((w.left == null || w.left!.color == _Color.black) &&
            (w.right == null || w.right!.color == _Color.black)) {
          // Case 2
          w.color = _Color.red;
          x = xParent;
          xParent = x.parent;
        } else {
          if (w.right == null || w.right!.color == _Color.black) {
            // Case 3
            w.left!.color = _Color.black;
            w.color = _Color.red;
            _rightRotate(w);
            w = xParent.right!;
          }
          // Case 4
          w.color = xParent.color;
          xParent.color = _Color.black;
          if (w.right != null) {
            w.right!.color = _Color.black;
          }
          _leftRotate(xParent);
          x = _root;
          xParent = x!.parent;
        }
      } else {
        // Same as "then" clause with "right" and "left" exchanged.
        var w = xParent.left!;
        if (w.color == _Color.red) {
          // Case 1
          w.color = _Color.black;
          xParent.color = _Color.red;
          _rightRotate(xParent);
          w = xParent.left!;
        }
        if ((w.right == null || w.right!.color == _Color.black) &&
            (w.left == null || w.left!.color == _Color.black)) {
          // Case 2
          w.color = _Color.red;
          x = xParent;
          xParent = x.parent;
        } else {
          if (w.left == null || w.left!.color == _Color.black) {
            // Case 3
            w.right!.color = _Color.black;
            w.color = _Color.red;
            _leftRotate(w);
            w = xParent.left!;
          }
          // Case 4
          w.color = xParent.color;
          xParent.color = _Color.black;
          if (w.left != null) {
            w.left!.color = _Color.black;
          }
          _rightRotate(xParent);
          x = _root;
          xParent = x!.parent;
        }
      }
    }
    if (x != null) {
      x.color = _Color.black;
    }
  }
}

enum _Color { red, black }

_Node<K, V> _treeMinimum<K, V>(_Node<K, V> x) {
  var current = x;
  while (current.left != null) {
    current = current.left!;
  }
  return current;
}

final class _Node<K, V> {
  final K key;
  V value;
  _Node<K, V>? left;
  _Node<K, V>? right;
  _Node<K, V>? parent;
  _Color color = _Color.red;

  _Node(this.key, this.value);

  _Node<K, V>? successor() {
    var x = this;
    final right = x.right;
    if (right != null) {
      return _treeMinimum(right);
    }
    var y = x.parent;
    while (y != null && x == y.right) {
      x = y;
      y = y.parent;
    }
    return y;
  }
}

final class Entry<K, V> {
  final K key;
  final V value;

  Entry(this.key, this.value);
}

final class _InsertResult<K, V> {
  final bool isNewEntry;
  final _Node<K, V>? newNode;
  final V? oldValue;

  _InsertResult(this.isNewEntry, this.newNode, this.oldValue);
}
