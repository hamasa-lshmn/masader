import 'package:masader/domain/pack_models.dart';

Map<String, int> _counts(dynamic m) {
  final out = <String, int>{};
  if (m is Map) {
    m.forEach((k, v) {
      out[k.toString()] = _int(v);
    });
  }
  return out;
}

String str(dynamic v) {
  if (v == null) return '';
  return v.toString();
}

int _int(dynamic v) {
  if (v is int) return v;
  if (v == null) return 0;
  return int.tryParse(v.toString()) ?? 0;
}

List<String> _strList(dynamic raw) {
  final out = <String>[];
  if (raw is List) {
    for (final x in raw) {
      final t = str(x);
      if (t.isNotEmpty) out.add(t);
    }
  }
  return out;
}

Pack parsePack(Map<String, dynamic> j) {
  final labels = <String, LabelDef>{};
  final rawLabels = j['labels'];
  if (rawLabels is Map) {
    rawLabels.forEach((key, value) {
      final name = key.toString();
      if (value is Map) {
        final ar = str(value['ar']);
        final en = str(value['en']);
        labels[name] = LabelDef(
          ar.isEmpty ? name : ar,
          en.isEmpty ? name : en,
          str(value['def_ar']),
          defEn: str(value['def_en']),
        );
      }
    });
  }

  final narrowedAr = <String, String>{};
  final narrowedEn = <String, String>{};
  final rawNarrowed = j['narrowed_questions'];
  if (rawNarrowed is List) {
    for (final nq in rawNarrowed) {
      if (nq is Map) {
        final id = str(nq['id']);
        if (id.isEmpty) continue;
        final qAr = str(nq['question_ar']);
        final qEn = str(nq['question_en']);
        if (qAr.isNotEmpty) narrowedAr[id] = qAr;
        if (qEn.isNotEmpty) narrowedEn[id] = qEn;
      }
    }
  }

  final subs = <SubQ>[];
  final rawSubs = j['subquestions'];
  if (rawSubs is Map) {
    rawSubs.forEach((key, value) {
      if (value is Map) {
        final id = key.toString();
        subs.add(_parseSub(
          id,
          value,
          narrowedQuestionAr: narrowedAr[id] ?? '',
          narrowedQuestionEn: narrowedEn[id] ?? '',
        ));
      }
    });
  }

  return Pack(
    str(j['claim_id']),
    str(j['claim_ar']),
    str(j['claim_note_ar']),
    j['claim_checkable'] == true,
    labels,
    subs,
    claimEn: str(j['claim_en']),
    claimNoteEn: str(j['claim_note_en']),
  );
}

SubQ _parseSub(
  String id,
  Map value, {
  String narrowedQuestionAr = '',
  String narrowedQuestionEn = '',
}) {
  final sources = <SourceItem>[];
  final list = value['sources'];
  if (list is List) {
    for (final item in list) {
      if (item is Map) sources.add(_parseSource(item));
    }
  }
  sources.sort((a, b) {
    final c = b.designRank.compareTo(a.designRank);
    if (c != 0) return c;
    final y = (int.tryParse(b.year) ?? 0).compareTo(int.tryParse(a.year) ?? 0);
    if (y != 0) return y;
    return b.citedBy.compareTo(a.citedBy);
  });

  final rawCov = value['coverage'];
  final cov = rawCov is Map ? rawCov : const <String, dynamic>{};
  final reviewed = cov['sources_reviewed'] is int
      ? cov['sources_reviewed'] as int
      : sources.length;

  var positions = _counts(cov['positions']);
  if (positions.isEmpty && sources.isNotEmpty) {
    positions = {
      'supports': 0,
      'contradicts': 0,
      'mixed': 0,
      'no_position': 0,
      'assumes': 0,
    };
    for (final s in sources) {
      positions[s.label] = (positions[s.label] ?? 0) + 1;
    }
  }

  var quotePositions = _counts(cov['quote_positions']);
  if (quotePositions.isEmpty && sources.isNotEmpty) {
    quotePositions = {
      'supports': 0,
      'contradicts': 0,
      'mixed': 0,
      'no_position': 0,
      'assumes': 0,
    };
    for (final s in sources) {
      for (final q in s.quotes) {
        quotePositions[q.label] = (quotePositions[q.label] ?? 0) + 1;
      }
    }
  }

  final coverage = Coverage(
    _int(cov['sources_found']),
    reviewed,
    positions,
    quotePositions,
    str(cov['opposition_state']),
    str(cov['opposition_note_ar']),
    str(cov['assumes_note_ar']),
    str(cov['counting_note_ar']),
    oppositionNoteEn: str(cov['opposition_note_en']),
    assumesNoteEn: str(cov['assumes_note_en']),
  );

  final institutional = <InstItem>[];
  final rawInst = value['institutional'];
  if (rawInst is List) {
    for (final it in rawInst) {
      if (it is! Map) continue;
      institutional.add(InstItem(
        str(it['title']),
        str(it['publisher']),
        str(it['url']),
        str(it['year']),
        str(it['note_ar']),
        noteEn: str(it['note_en']),
      ));
    }
  }

  GapInfo? gap;
  final gapRaw = cov['evidence_gap'];
  if (gapRaw is Map) {
    final st = _strList(gapRaw['statements']);
    final stEn = _strList(gapRaw['statements_en']);
    final searchedRaw = gapRaw['searched'];
    final searchedMap =
        searchedRaw is Map ? searchedRaw : const <String, dynamic>{};
    final dbs = _strList(searchedMap['databases']);
    gap = GapInfo(
      st,
      _int(searchedMap['queries']),
      _int(gapRaw['direct_count']),
      _int(gapRaw['systematic_reviews']),
      _int(gapRaw['opposing_sources']),
      _int(gapRaw['related_count']),
      _int(gapRaw['institutional_count']),
      dbs,
      str(searchedMap['date']),
      statementsEn: stEn,
    );
  }

  final gapQuestionAr = gapRaw is Map ? str(gapRaw['question_ar']) : '';
  final gapQuestionEn = gapRaw is Map ? str(gapRaw['question_en']) : '';
  final questionAr = narrowedQuestionAr.isNotEmpty
      ? narrowedQuestionAr
      : (str(value['question_ar']).isNotEmpty
          ? str(value['question_ar'])
          : gapQuestionAr);
  final questionEn = narrowedQuestionEn.isNotEmpty
      ? narrowedQuestionEn
      : (str(value['question_en']).isNotEmpty
          ? str(value['question_en'])
          : gapQuestionEn);

  return SubQ(
    id,
    questionAr,
    questionEn,
    coverage,
    sources,
    institutional,
    gap,
  );
}

SourceItem _parseSource(Map x) {
  final rawRubric = x['rubric'];
  final rub = rawRubric is Map ? rawRubric : const <String, dynamic>{};
  final label = str(x['label']);
  final isPreprint = x['is_preprint'] == true;

  final types = <String>[];
  final rawTypes = x['study_type'];
  if (rawTypes is List) {
    for (final t in rawTypes) {
      final s = str(t).trim();
      if (s.isNotEmpty) types.add(s);
    }
  } else if (rawTypes is String) {
    final s = rawTypes.trim();
    if (s.isNotEmpty) types.add(s);
  }

  final quotes = <Quote>[];
  final rawQuotes = x['quotes'];
  if (rawQuotes is List) {
    for (final q in rawQuotes) {
      if (q is! Map) continue;
      final quoteLabel = str(q['label']);
      final resolved = quoteLabel.isNotEmpty
          ? quoteLabel
          : (label.isNotEmpty ? label : 'mixed');
      quotes.add(Quote(str(q['en']), str(q['ar']), resolved));
    }
  }

  final bucket = str(x['bucket']);
  return SourceItem(
    doi: str(x['doi']),
    title: str(x['title']),
    journal: str(x['journal']),
    year: str(x['year']),
    url: str(x['url']),
    label: label.isEmpty ? 'mixed' : label,
    bucket: bucket.isEmpty ? 'direct' : bucket,
    studyType: types,
    isPreprint: isPreprint,
    citedBy: _int(x['cited_by']),
    designRank: rub['design_rank'] is int
        ? rub['design_rank'] as int
        : (isPreprint ? 0 : 1),
    designLabel: str(rub['design_label']),
    labelNoteAr: str(x['label_note_ar']),
    quoteTextNoteAr: str(x['quote_text_note_ar']),
    quoteTextNoteEn: str(x['quote_text_note_en']),
    quotes: quotes,
  );
}

// ---------------------------------------------------------------------------
// App shell
// ---------------------------------------------------------------------------
