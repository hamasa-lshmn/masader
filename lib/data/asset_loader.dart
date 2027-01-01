import 'dart:async';
import 'package:flutter/services.dart' show rootBundle;

Future<String> rootBundleLoader(String path) => rootBundle.loadString(path);
