String? validateName(String? value) {
  if (value == null || value.isEmpty) {
    return "Name is required";
  }
  if (!RegExp(r"^[a-zA-Z]+$").hasMatch(value)) {
    return "Only English letters allowed";
  }
  if (value.length > 8) {
    return "Max 8 characters";
  }
  return null;
}

String? validateProjectName(String? value) {
  if (value == null || value.isEmpty) {
    return "Project name is required";
  }
  if (value.length > 15) {
    return "Max 15 characters";
  }
  return null;
}

/// Splits pasted issue links on commas and new lines, and drops empty ones.
/// The server needs at least one entry, so an empty list becomes one blank.
List<String> parseIssueLinks(String text) {
  final links = text.split(RegExp(r'[,\n]')).map((l) => l.trim()).where((l) => l.isNotEmpty).toSet().toList();
  return links.isEmpty ? [''] : links;
}

/// Whether a link may be opened. Links come from other people, so anything
/// that is not a web page, such as "javascript:", is left alone.
bool isWebLink(String link) {
  final uri = Uri.tryParse(link);
  return uri != null && (uri.isScheme('https') || uri.isScheme('http')) && uri.host.isNotEmpty;
}

/// The end of a link, such as "browse/PAY-101", which is the part that tells
/// issues apart. Text that is not a link is returned unchanged.
String shortIssueName(String link) {
  final uri = Uri.tryParse(link);
  if (uri == null || !uri.hasScheme) return link;
  final parts = uri.pathSegments.where((p) => p.isNotEmpty).toList();
  if (parts.isEmpty) return uri.host;
  return parts.sublist(parts.length > 2 ? parts.length - 2 : 0).join('/');
}
