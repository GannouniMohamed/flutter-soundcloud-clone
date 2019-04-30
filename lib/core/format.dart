/// `3:07`, or `1:02:45` once the duration reaches an hour.
String formatDuration(Duration duration) {
  final hours = duration.inHours;
  final minutes = duration.inMinutes.remainder(60);
  final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
  if (hours > 0) {
    return '$hours:${minutes.toString().padLeft(2, '0')}:$seconds';
  }
  return '$minutes:$seconds';
}

/// `950`, `1.2K`, `3.4M`.
String formatCount(int count) {
  if (count >= 1000000) return '${_oneDecimal(count / 1000000)}M';
  if (count >= 1000) return '${_oneDecimal(count / 1000)}K';
  return '$count';
}

String _oneDecimal(double value) {
  final text = value.toStringAsFixed(1);
  return text.endsWith('.0') ? text.substring(0, text.length - 2) : text;
}
