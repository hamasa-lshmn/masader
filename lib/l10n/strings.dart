
class Strings {
  final bool ar;
  const Strings(this.ar);
  String get appTitle => ar ? 'المصادر' : 'Sources';
  String get tagline => ar
      ? 'مش بنقول رأينا. بنوريك المصادر بتقول إيه، وتاريخها، وفين بتختلف.'
      : 'We do not give an opinion. We show what the sources say, when they were published, and where they disagree.';
  String get covered => ar ? 'الأسئلة اللي فيها' : 'Questions in this build';
  String get checkableQuestion =>
      ar ? 'السؤال اللي بنجاوب عليه' : 'The question we check';
  String get whatSourcesSaid => ar ? 'اللي المصادر قالته' : 'What the sources say';
  String get notOurVerdict => ar
      ? 'إحنا مش بنقول مين صح. بنعدّ اللي اتنشر، وبنسمّي قواعد العدّ.'
      : 'We are not saying who is right. We count what was published, and we name the counting rules.';
  String get strongest => ar ? 'الأقوى' : 'Strongest';
  String get conflict => ar ? 'فين بيتعارضوا' : 'Where they disagree';
  String get howRanked => ar ? 'إزاي رتبنا القوة' : 'How we ranked strength';
  String get translation => ar ? 'ترجمة' : 'translation';
  String get perSource => ar ? 'العدّ لكل مصدر' : 'counted per source';
  String get doi => ar ? 'رقم المصدر (DOI)' : 'DOI';
  String get copyDoi => ar ? 'نسخ DOI' : 'Copy DOI';
  String get copyUrl => ar ? 'نسخ الرابط' : 'Copy link';
  String get openSource => ar ? 'افتح المصدر' : 'Open';
  String get preprint =>
      ar ? 'مسوّدة بحث مش محكّمة' : 'preprint, not peer reviewed';
  String get sources => ar ? 'مصدر' : 'sources';
  String get askOther => ar ? 'حاجة تانية في دماغك؟' : 'Something else on your mind?';
  String get noPackTitle => ar
      ? 'مفيش عندنا حاجة مراجَعة عن الموضوع ده'
      : 'We hold nothing reviewed on this subject';
  String get noPackBody => ar
      ? 'النسخة دي فيها ٣ أسئلة مراجَعة بس، وكل واحدة اتراجعت مصدر مصدر. مش بنخمّن ومش بنولّد كلام — لكن تقدر تجرّب البحث المباشر على الأبحاث المنشورة، أو تقرا الأسئلة المراجَعة تحت.'
      : 'This build holds three reviewed questions only, each checked source by source. We do not guess and we do not generate text — you can try Live Search across published papers, or read the reviewed questions below.';
  String get noPackCTA =>
      ar ? 'شوف الأسئلة اللي عندنا' : 'See the questions we do hold';
  String get tryLiveSearch => ar ? 'جرّب البحث المباشر' : 'Try Live Search';
  String get about => ar ? 'عن التطبيق' : 'About';
  String get aboutBody => ar
      ? 'في وضع «مراجَع» (شغال من غير إنترنت)، كل اقتباس اتسحب من ملخص البحث المنشور واتأكد إنه موجود بالنص، وكل مصدر اتفحص إنه مش مسحوب في Crossref. وفي «البحث المباشر»، التطبيق بيدوّر لحظيًا في Europe PMC وOpenAlex ويفحص السحب في Crossref بدون توليد ملخصات أو تصنيف مواقف. الاقتباس الإنجليزي هو الأصل، والترجمة تحته ومكتوب عليها ترجمة.'
      : 'In Reviewed mode (works offline), every quote was pulled verbatim from the published abstract and checked for retraction in Crossref. In Live Search, the app queries Europe PMC and OpenAlex directly and checks Crossref for retractions without generating summaries or stance labels. The English quote is the original; the translation sits under it and is labelled.';
  String get refusals =>
      ar ? 'التطبيق بيرفض يعمل إيه' : 'What this app refuses to do';
  String get loading => ar ? 'بنقرا المصادر…' : 'Reading the sources…';
  String get emptyPack => ar
      ? 'الملف موجود، بس مفيش فيه مصادر مراجَعة.'
      : 'The pack exists but holds no reviewed sources.';
  String get sourcesLine => ar ? 'بيانات المصادر' : 'Where the data comes from';
  String get sourcesBody => ar
      ? 'أبحاث من Europe PMC وOpenAlex، وفحص السحب من Crossref وOpenAlex. الخط العربي مرخّص بـOFL.'
      : 'Records from Europe PMC and OpenAlex; retraction checks via Crossref and OpenAlex. Arabic type under the OFL.';
  String get langToggle => ar ? 'EN' : 'ع';
  String get institutionalSection =>
      ar ? 'مصادر مؤسسية' : 'Institutional sources';
  String get noInstitutional => ar
      ? 'مفيش مصادر مؤسسية مراجَعة على السؤال ده في النسخة دي.'
      : 'No institutional sources reviewed for this question in this build.';
  String get institutionalRule => ar
      ? 'المصادر المؤسسية دي مش بتتحسب في العدّ ومش بتتقرا كدليل زي البحث المحكّم.'
      : 'These institutional sources are not counted and not read as evidence the way a peer-reviewed paper is.';
  String get gapTitle => ar ? 'الفجوة في الدليل' : 'Evidence gap';
  String get reviewedTab => ar ? 'مراجَع' : 'Reviewed';
  String get liveTab => ar ? 'بحث مباشر' : 'Live';
  String get absenceLine => ar
      ? 'عدم وجود دليل مش دليل على عدم الوجود. إحنا بنقول اللي لقيناه واللي ملقيناهوش، مش أكتر.'
      : 'Absence of evidence is not evidence of absence. We report what we found and what we did not, nothing more.';
}
