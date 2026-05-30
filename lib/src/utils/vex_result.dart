/// Typed result returned when a pushed route is popped.
///
/// ```dart
/// final result = await VexNavigator.of(context).push('editProfile');
/// if (result.isOk) {
///   final profile = result.value as UserProfile;
/// }
/// ```
sealed class VexResult<T> {
  const VexResult();

  bool get isOk => this is VexOk<T>;
  bool get isErr => this is VexErr<T>;
  bool get isCancelled => this is VexCancelled<T>;

  T? get valueOrNull => isOk ? (this as VexOk<T>).value : null;

  /// Unwrap the value or throw.
  T get value {
    if (this is VexOk<T>) {
      return (this as VexOk<T>).value;
    }
    throw StateError('VexResult is not Ok: $this');
  }

  /// Apply [onOk], [onErr], or [onCancelled] based on which variant this is.
  R when<R>({
    required R Function(T value) onOk,
    required R Function(Object error) onErr,
    required R Function() onCancelled,
  }) {
    return switch (this) {
      VexOk<T>(:final value) => onOk(value),
      VexErr<T>(:final error) => onErr(error),
      VexCancelled<T>() => onCancelled(),
    };
  }
}

/// Successful result carrying a value.
final class VexOk<T> extends VexResult<T> {
  const VexOk(this.value);
  @override
  final T value;
  @override
  String toString() => 'VexOk($value)';
}

/// Error result.
final class VexErr<T> extends VexResult<T> {
  const VexErr(this.error);
  final Object error;
  @override
  String toString() => 'VexErr($error)';
}

/// Cancelled (user pressed back without providing a result).
final class VexCancelled<T> extends VexResult<T> {
  const VexCancelled();
  @override
  String toString() => 'VexCancelled()';
}
