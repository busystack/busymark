import 'dart:convert';

import 'package:crypto/crypto.dart';

/// Identity of the decoded editor text used by search and reference ranges.
String sourceDigest(String source) =>
    sha256.convert(utf8.encode(source)).toString();
