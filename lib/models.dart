/// Anything the learner can study. [id] is the key for saved progress, so
/// never reuse or rename one after release.
sealed class StudyItem {
  const StudyItem(this.id, this.title, this.topic, this.why);
  final String id, title, topic, why;

  List<Part> get parts;
}

const triageTopic = 'Alert triage';
const noTechnique = 'None: no attack here';
const realThreat = 'Real threat';
const notThreat = 'Not a threat';
const severities = ['Low', 'Medium', 'High', 'Critical'];

/// One thing to answer. [skill] groups results on the Progress tab.
class Part {
  const Part(
    this.skill,
    this.prompt,
    this.options,
    this.accepted, {
    this.shuffle = true,
  });
  final String skill, prompt;
  final List<String> options;
  final Set<String> accepted;
  final bool shuffle;
}

/// A quiz question. The first option is the right one; the screen shuffles.
class Question extends StudyItem {
  const Question(String id, String topic, String text, this.options, String why)
    : super(id, text, topic, why);
  final List<String> options;

  @override
  List<Part> get parts => [
    Part(topic, title, options, {options.first}),
  ];
}

/// A made-up alert to triage.
class Drill extends StudyItem {
  const Drill({
    required String id,
    required String title,
    required this.rule,
    required this.level,
    required this.host,
    required this.time,
    required this.log,
    required this.context,
    required this.severity,
    this.technique,
    required this.otherTechniques,
    required this.next,
    required this.otherNext,
    required String why,
  }) : super(id, title, triageTopic, why);

  final String rule, host, time, log, context;
  final int level;

  /// Every severity a reasonable analyst could defend.
  final Set<String> severity;

  /// Null when the alert is not an attack.
  final String? technique;
  final List<String> otherTechniques;
  final String next;
  final List<String> otherNext;

  bool get threat => technique != null;

  @override
  List<Part> get parts => [
    Part(
      'Verdict',
      'Is this a real threat?',
      const [realThreat, notThreat],
      {threat ? realThreat : notThreat},
      shuffle: false,
    ),
    Part('Severity', 'How severe is it?', severities, severity, shuffle: false),
    Part(
      'ATT&CK technique',
      'Which ATT&CK technique fits best?',
      [?technique, ...otherTechniques, noTechnique],
      {technique ?? noTechnique},
    ),
    Part('Next step', 'What do you do first?', [next, ...otherNext], {next}),
  ];
}
