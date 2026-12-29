class LearningTopic {
  const LearningTopic({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.words,
    required this.practiceTip,
  });

  final String title;
  final String subtitle;
  final String icon;
  final List<String> words;
  final String practiceTip;
}

const learningTopics = [
  LearningTopic(
    title: 'Daily Life',
    subtitle: 'Words for everyday moments & habits',
    icon: '☀',
    practiceTip:
        'Use these words when talking about your schedule, errands, and daily routines.',
    words: [
      'routine',
      'convenient',
      'errand',
      'habit',
      'chores',
      'commute',
      'punctual',
      'budget',
      'leisure',
      'tidy',
    ],
  ),
  LearningTopic(
    title: 'Education',
    subtitle: 'Learn, study, analyze and grow',
    icon: '✦',
    practiceTip:
        'Helpful for essays, classroom discussions, and explaining ideas clearly.',
    words: [
      'curiosity',
      'research',
      'analyze',
      'scholar',
      'curriculum',
      'comprehend',
      'mentor',
      'thesis',
      'syllabus',
      'lecture',
    ],
  ),
  LearningTopic(
    title: 'Technology',
    subtitle: 'Navigate modern software and tools',
    icon: '⌘',
    practiceTip:
        'Essential terms for digital products, engineering teams, and tech news.',
    words: [
      'innovation',
      'algorithm',
      'interface',
      'artificial',
      'automation',
      'bandwidth',
      'encryption',
      'scalable',
      'software',
      'analytics',
    ],
  ),
  LearningTopic(
    title: 'Business',
    subtitle: 'Ideas for strategy, teams and growth',
    icon: '↗',
    practiceTip:
        'Great for planning projects, pitching proposals, and business meetings.',
    words: [
      'strategy',
      'negotiate',
      'revenue',
      'collaborate',
      'enterprise',
      'stakeholder',
      'forecast',
      'profit',
      'agenda',
      'milestone',
    ],
  ),
  LearningTopic(
    title: 'Communication',
    subtitle: 'Express yourself with clarity and warmth',
    icon: '◎',
    practiceTip:
        'Strong communication relies on clear phrasing, empathy, and active listening.',
    words: [
      'articulate',
      'empathy',
      'persuasive',
      'converse',
      'clarify',
      'feedback',
      'eloquent',
      'rapport',
      'listen',
      'concise',
    ],
  ),
  LearningTopic(
    title: 'Travel',
    subtitle: 'Make every journey smooth and memorable',
    icon: '⌁',
    practiceTip:
        'Practice these before trips for airports, directions, and local hospitality.',
    words: [
      'itinerary',
      'destination',
      'wanderlust',
      'navigate',
      'excursion',
      'boarding',
      'customs',
      'souvenir',
      'landmark',
      'hospitality',
    ],
  ),
  LearningTopic(
    title: 'Emotions',
    subtitle: 'Find the right word for every feeling',
    icon: '♡',
    practiceTip:
        'Naming emotions accurately helps you connect more deeply with others.',
    words: [
      'gratitude',
      'resilient',
      'serenity',
      'elated',
      'compassion',
      'optimism',
      'anxious',
      'confident',
      'nostalgia',
      'relief',
    ],
  ),
  LearningTopic(
    title: 'Professional English',
    subtitle: 'Communicate effectively at work',
    icon: '▤',
    practiceTip:
        'Ideal for interviews, status updates, emails, and workplace leadership.',
    words: [
      'proactive',
      'deadline',
      'concise',
      'expertise',
      'delegate',
      'integrity',
      'initiative',
      'diplomatic',
      'deliverable',
      'accountable',
    ],
  ),
];

const dailyWords = [
  'eloquent',
  'serendipity',
  'resilient',
  'curiosity',
  'articulate',
  'vibrant',
  'meticulous',
  'empathy',
  'pragmatic',
  'diligent',
  'persevere',
  'candid',
  'clarity',
  'versatile',
  'gratitude',
  'tenacious',
  'harmonious',
  'insightful',
  'proactive',
  'diplomatic',
  'authentic',
  'resourceful',
  'lucid',
  'steadfast',
  'inventive',
  'courteous',
  'ambitious',
  'coherent',
  'composed',
  'mindful',
];
