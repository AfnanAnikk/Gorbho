import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/services.dart';

/// Pure-Dart runtime for Gorbho's 12 trained LightGBM v4 binary text models.
///
/// Runs 100% locally on-device with zero native plugins and zero network calls.
/// Automatically chooses:
/// - **Path A**: no earlier C-section (`priorCSections == 0`)
/// - **Path B**: one earlier C-section (`priorCSections == 1`)
/// - **Path C**: induction already booked (uses `prior_csections` as a feature)
/// And the matching variant (`_full`, `_no_weight`, `_no_bmi`, `_no_weight_no_bmi`)
/// based on which optional fields are provided.
class LightGbmEngine {
  LightGbmEngine._();

  static final LightGbmEngine instance = LightGbmEngine._();

  Map<String, _ModelMeta>? _metaByKey;
  final Map<String, _GbmModel> _cache = {};

  /// Selects the exact model key matching [priorCSections], [inductionBooked],
  /// and whether [hasBmi] / [hasEfw] are available.
  static String selectModelKey({
    required int priorCSections,
    required bool inductionBooked,
    required bool hasBmi,
    required bool hasEfw,
  }) {
    final String path;
    if (inductionBooked) {
      path = 'path_C';
    } else if (priorCSections >= 1) {
      path = 'path_B';
    } else {
      path = 'path_A';
    }

    final String suffix;
    if (hasBmi && hasEfw) {
      suffix = 'full';
    } else if (hasBmi && !hasEfw) {
      suffix = 'no_weight';
    } else if (!hasBmi && hasEfw) {
      suffix = 'no_bmi';
    } else {
      suffix = 'no_weight_no_bmi';
    }

    return '${path}_$suffix';
  }

  Future<void> _ensureMeta() async {
    if (_metaByKey != null) return;
    final raw = await rootBundle.loadString('assets/models/model_info.json');
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    final models = decoded['models'] as Map<String, dynamic>;

    _metaByKey = models.map((key, value) {
      final map = value as Map<String, dynamic>;
      return MapEntry(
        key,
        _ModelMeta(
          cols: (map['cols'] as List<dynamic>).cast<String>(),
          slope: (map['slope'] as num).toDouble(),
          intercept: (map['intercept'] as num).toDouble(),
        ),
      );
    });
  }

  Future<_GbmModel> _loadModel(String key) async {
    final cached = _cache[key];
    if (cached != null) return cached;

    await _ensureMeta();
    final meta = _metaByKey![key];
    if (meta == null) {
      throw StateError('Unknown LightGBM model key: $key');
    }

    final txt = await rootBundle.loadString('assets/models/$key.txt');
    final parsed = _GbmModel.parse(txt, meta);
    _cache[key] = parsed;
    return parsed;
  }

  /// Runs calibrated C-section probability inference on-device.
  ///
  /// Missing optional features should be passed as `null` (or omitted from
  /// [features]); LightGBM's native `default_left` / `NaN` routing handles them.
  Future<LightGbmPrediction> predict({
    required Map<String, double?> features,
    required int priorCSections,
    bool inductionBooked = false,
  }) async {
    final hasBmi = _isPresent(features['bmi']);
    final hasEfw = _isPresent(features['efw_proxy_g']);

    final key = selectModelKey(
      priorCSections: priorCSections,
      inductionBooked: inductionBooked,
      hasBmi: hasBmi,
      hasEfw: hasEfw,
    );

    final model = await _loadModel(key);
    final rawLogit = model.predictRawLogit(features);
    final calibratedLogit =
        model.meta.slope * rawLogit + model.meta.intercept;
    final probability = _sigmoid(calibratedLogit);

    return LightGbmPrediction(
      modelKey: key,
      probability: probability,
      rawLogit: rawLogit,
      calibratedLogit: calibratedLogit,
      featureCount: model.meta.cols.length,
    );
  }

  /// Returns the currently loaded feature names for [modelKey] (useful for tests).
  Future<List<String>> modelFeatures(String modelKey) async {
    await _ensureMeta();
    return List<String>.unmodifiable(_metaByKey![modelKey]?.cols ?? const []);
  }

  static bool _isPresent(double? value) => value != null && !value.isNaN;

  static double _sigmoid(double x) {
    if (x >= 0) {
      final z = math.exp(-x);
      return 1.0 / (1.0 + z);
    } else {
      final z = math.exp(x);
      return z / (1.0 + z);
    }
  }
}

/// Output from [LightGbmEngine.predict].
class LightGbmPrediction {
  const LightGbmPrediction({
    required this.modelKey,
    required this.probability,
    required this.rawLogit,
    required this.calibratedLogit,
    required this.featureCount,
  });

  final String modelKey;

  /// Calibrated probability of C-section (`0.0` to `1.0`).
  final double probability;

  final double rawLogit;
  final double calibratedLogit;
  final int featureCount;
}

class _ModelMeta {
  const _ModelMeta({
    required this.cols,
    required this.slope,
    required this.intercept,
  });

  final List<String> cols;
  final double slope;
  final double intercept;
}

class _GbmModel {
  const _GbmModel({
    required this.meta,
    required this.featureNames,
    required this.trees,
  });

  final _ModelMeta meta;
  final List<String> featureNames;
  final List<_GbmTree> trees;

  double predictRawLogit(Map<String, double?> featureMap) {
    final values = List<double>.filled(featureNames.length, double.nan);
    for (var i = 0; i < featureNames.length; i++) {
      final v = featureMap[featureNames[i]];
      if (v != null && !v.isNaN) {
        values[i] = v;
      }
    }

    var sum = 0.0;
    for (var i = 0; i < trees.length; i++) {
      sum += trees[i].evaluate(values);
    }
    return sum;
  }

  static _GbmModel parse(String content, _ModelMeta meta) {
    final lines = content.split('\n');
    List<String> featureNames = meta.cols;
    final trees = <_GbmTree>[];

    List<int>? splitFeature;
    List<double>? threshold;
    List<int>? decisionType;
    List<int>? leftChild;
    List<int>? rightChild;
    List<double>? leafValue;
    var inTree = false;

    void flushTree() {
      if (!inTree ||
          splitFeature == null ||
          threshold == null ||
          decisionType == null ||
          leftChild == null ||
          rightChild == null ||
          leafValue == null) {
        return;
      }
      trees.add(
        _GbmTree(
          splitFeature: splitFeature!,
          threshold: threshold!,
          decisionType: decisionType!,
          leftChild: leftChild!,
          rightChild: rightChild!,
          leafValue: leafValue!,
        ),
      );
      splitFeature = null;
      threshold = null;
      decisionType = null;
      leftChild = null;
      rightChild = null;
      leafValue = null;
      inTree = false;
    }

    for (final rawLine in lines) {
      final line = rawLine.trim();
      if (line.isEmpty) continue;

      if (line.startsWith('feature_names=')) {
        featureNames = line.substring('feature_names='.length).split(' ');
      } else if (line.startsWith('Tree=')) {
        flushTree();
        inTree = true;
      } else if (line.startsWith('end of trees')) {
        flushTree();
        break;
      } else if (inTree) {
        if (line.startsWith('split_feature=')) {
          splitFeature = _parseInts(line, 'split_feature=');
        } else if (line.startsWith('threshold=')) {
          threshold = _parseDoubles(line, 'threshold=');
        } else if (line.startsWith('decision_type=')) {
          decisionType = _parseInts(line, 'decision_type=');
        } else if (line.startsWith('left_child=')) {
          leftChild = _parseInts(line, 'left_child=');
        } else if (line.startsWith('right_child=')) {
          rightChild = _parseInts(line, 'right_child=');
        } else if (line.startsWith('leaf_value=')) {
          leafValue = _parseDoubles(line, 'leaf_value=');
        }
      }
    }
    flushTree();

    return _GbmModel(
      meta: meta,
      featureNames: featureNames,
      trees: trees,
    );
  }

  static List<int> _parseInts(String line, String prefix) {
    final rest = line.substring(prefix.length).trim();
    if (rest.isEmpty) return const [];
    return rest.split(' ').map(int.parse).toList(growable: false);
  }

  static List<double> _parseDoubles(String line, String prefix) {
    final rest = line.substring(prefix.length).trim();
    if (rest.isEmpty) return const [];
    return rest.split(' ').map(double.parse).toList(growable: false);
  }
}

class _GbmTree {
  const _GbmTree({
    required this.splitFeature,
    required this.threshold,
    required this.decisionType,
    required this.leftChild,
    required this.rightChild,
    required this.leafValue,
  });

  final List<int> splitFeature;
  final List<double> threshold;
  final List<int> decisionType;
  final List<int> leftChild;
  final List<int> rightChild;
  final List<double> leafValue;

  double evaluate(List<double> features) {
    // Handle degenerate single-leaf tree safely.
    if (splitFeature.isEmpty) return leafValue[0];

    var node = 0;
    while (node >= 0) {
      final fIdx = splitFeature[node];
      final val = features[fIdx];
      final dt = decisionType[node];
      final defaultLeft = (dt & 2) != 0;
      final missingType = (dt >> 2) & 3;

      bool goLeft;
      if (missingType == 2 && val.isNaN) {
        goLeft = defaultLeft;
      } else if (missingType == 1 && val.abs() <= 1e-35) {
        goLeft = defaultLeft;
      } else if (val.isNaN) {
        // LightGBM treats NaN as default_left when missing_type == None.
        goLeft = defaultLeft;
      } else {
        goLeft = val <= threshold[node];
      }

      node = goLeft ? leftChild[node] : rightChild[node];
    }

    return leafValue[~node];
  }
}
