import '../models/word_entry.dart';

WordEntry _w(
  String word,
  String phonetic,
  String simple,
  List<WordMeaning> meanings, {
  List<String> syn = const [],
  List<String> ant = const [],
}) => WordEntry(
  word: word,
  phonetic: phonetic,
  audioUrl: null,
  meanings: meanings,
  simpleExplanation: simple,
  extraSynonyms: syn,
  extraAntonyms: ant,
  isOffline: true,
);

WordMeaning _m(
  String pos,
  List<(String, String?)> defs, {
  List<String> syn = const [],
  List<String> ant = const [],
}) => WordMeaning(
  partOfSpeech: pos,
  definitions: defs
      .map(
        (d) => WordDefinition(
          text: d.$1,
          example: d.$2,
          synonyms: const [],
          antonyms: const [],
        ),
      )
      .toList(),
  synonyms: syn,
  antonyms: ant,
);

final Map<String, WordEntry> curatedVocabulary = {
  // Daily Life
  'routine': _w(
    'routine',
    '/ruːˈtiːn/',
    'The regular order of things you do each day.',
    [
      _m('noun', [
        (
          'A sequence of actions regularly followed.',
          'Reading for twenty minutes before bed became her evening routine.',
        ),
        (
          'A set series of movements or jokes performed for an audience.',
          'The dancer practiced the new routine twice.',
        ),
      ]),
      _m('adjective', [
        (
          'Done as part of normal regular procedure rather than for a special reason.',
          'He went to the clinic for a routine checkup.',
        ),
      ]),
    ],
    syn: ['schedule', 'habit', 'custom'],
    ant: ['unusual', 'spontaneous'],
  ),
  'convenient': _w(
    'convenient',
    '/kənˈviːniənt/',
    'Easy to use, reach, or fit into your plans without trouble.',
    [
      _m('adjective', [
        (
          'Fitting in well with a person’s needs, activities, and plans.',
          'Let me know a time that is convenient for our call.',
        ),
        (
          'Situated close by and easy to reach.',
          'The train station is very convenient for commuters.',
        ),
      ]),
    ],
    syn: ['handy', 'practical', 'accessible'],
    ant: ['inconvenient', 'awkward'],
  ),
  'errand': _w(
    'errand',
    '/ˈɛrənd/',
    'A short trip to get something done, such as mailing a letter or buying groceries.',
    [
      _m('noun', [
        (
          'A short journey undertaken to deliver or collect something.',
          'I need to run a quick errand at the post office before lunch.',
        ),
        (
          'The purpose or task of such a trip.',
          'She completed all her weekend errands by noon.',
        ),
      ]),
    ],
    syn: ['task', 'chore', 'mission'],
    ant: ['leisure', 'rest'],
  ),
  'habit': _w(
    'habit',
    '/ˈhæbɪt/',
    'Something you do often and almost automatically.',
    [
      _m('noun', [
        (
          'A settled or regular tendency or practice, especially one hard to stop.',
          'Drinking water first thing in the morning is a healthy habit.',
        ),
        (
          'An automatic pattern of behavior in reaction to a situation.',
          'He checked his watch out of habit.',
        ),
      ]),
    ],
    syn: ['custom', 'practice', 'tendency'],
    ant: ['novelty', 'exception'],
  ),
  'chores': _w(
    'chores',
    '/tʃɔːrz/',
    'Everyday household tasks like washing dishes, sweeping, or laundry.',
    [
      _m('noun', [
        (
          'Routine tasks, especially household ones.',
          'The siblings divided the weekend chores fairly.',
        ),
        (
          'Small unpleasant or boring jobs that still must be done.',
          'Sorting receipts felt like a tiring chore.',
        ),
      ]),
    ],
    syn: ['tasks', 'duties', 'errands'],
    ant: ['pastime', 'recreation'],
  ),
  'commute': _w(
    'commute',
    '/kəˈmjuːt/',
    'The regular trip between your home and your workplace or school.',
    [
      _m('verb', [
        (
          'Travel some distance between one’s home and place of work regularly.',
          'She commutes forty minutes by bus every morning.',
        ),
      ]),
      _m('noun', [
        (
          'A regular journey between home and work or school.',
          'Listening to podcasts makes my daily commute enjoyable.',
        ),
      ]),
    ],
    syn: ['travel', 'journey', 'transit'],
    ant: ['stay', 'remain'],
  ),
  'punctual': _w(
    'punctual',
    '/ˈpʌŋktʃuəl/',
    'Arriving or doing something right on time, never late.',
    [
      _m('adjective', [
        (
          'Happening or doing something at the agreed or proper time.',
          'Being punctual shows respect for everyone’s schedule.',
        ),
        (
          'Prompt and reliable in meeting deadlines.',
          'The courier service is known for punctual deliveries.',
        ),
      ]),
    ],
    syn: ['prompt', 'timely', 'reliable'],
    ant: ['tardy', 'late'],
  ),
  'budget': _w(
    'budget',
    '/ˈbʌdʒɪt/',
    'A plan for how much money you earn and spend over a period of time.',
    [
      _m('noun', [
        (
          'An estimate of income and expenditure for a set period.',
          'We created a monthly budget to track groceries and savings.',
        ),
      ]),
      _m('verb', [
        (
          'Allow or provide a particular amount of money in a plan.',
          'Remember to budget extra funds for unexpected repairs.',
        ),
      ]),
    ],
    syn: ['plan', 'allowance', 'allocation'],
    ant: ['overspend', 'splurge'],
  ),
  'leisure': _w(
    'leisure',
    '/ˈliːʒər/',
    'Free time when you are not working and can relax or enjoy hobbies.',
    [
      _m('noun', [
        (
          'Use of free time for enjoyment and rest.',
          'She spends her leisure reading novels and gardening.',
        ),
        (
          'Freedom from pressing duties or obligations.',
          'Take your time and browse the gallery at your leisure.',
        ),
      ]),
    ],
    syn: ['relaxation', 'recreation', 'rest'],
    ant: ['labor', 'toil'],
  ),
  'tidy': _w(
    'tidy',
    '/ˈtaɪdi/',
    'Neat, clean, and arranged in good order.',
    [
      _m('adjective', [
        (
          'Arranged neatly and in order.',
          'A tidy desk helps me focus on writing.',
        ),
      ]),
      _m('verb', [
        (
          'Bring order to; arrange neatly.',
          'Let’s tidy the living room before our guests arrive.',
        ),
      ]),
    ],
    syn: ['neat', 'organized', 'orderly'],
    ant: ['messy', 'cluttered'],
  ),

  // Education
  'curiosity': _w(
    'curiosity',
    '/ˌkjʊəriˈɒsɪti/',
    'A strong desire to learn, ask questions, and discover how things work.',
    [
      _m('noun', [
        (
          'A strong desire to know or learn something.',
          'Her natural curiosity led her to explore astronomy.',
        ),
        (
          'An unusual or interesting object or fact.',
          'The antique compass was a prized curiosity in the museum.',
        ),
      ]),
    ],
    syn: ['inquisitiveness', 'interest', 'wonder'],
    ant: ['indifference', 'apathy'],
  ),
  'research': _w(
    'research',
    '/rɪˈsɜːrtʃ/',
    'Careful study to discover new facts or understand a topic deeply.',
    [
      _m('noun', [
        (
          'Systematic investigation into materials and sources to establish facts.',
          'Medical research has led to safer treatments.',
        ),
      ]),
      _m('verb', [
        (
          'Investigate systematically.',
          'Before buying a laptop, I like to research battery life and reviews.',
        ),
      ]),
    ],
    syn: ['study', 'investigation', 'inquiry'],
    ant: ['guesswork', 'neglect'],
  ),
  'analyze': _w(
    'analyze',
    '/ˈænəlaɪz/',
    'To examine something piece by piece so you understand it clearly.',
    [
      _m('verb', [
        (
          'Examine methodically and in detail to explain or interpret.',
          'The students learned to analyze data from their science experiment.',
        ),
        (
          'Break down a complex topic into smaller parts.',
          'Let’s analyze the argument before replying.',
        ),
      ]),
    ],
    syn: ['examine', 'evaluate', 'inspect'],
    ant: ['ignore', 'overlook'],
  ),
  'scholar': _w(
    'scholar',
    '/ˈskɒlər/',
    'A person who studies a subject deeply and has wide academic knowledge.',
    [
      _m('noun', [
        (
          'A specialist in a particular branch of study.',
          'The history scholar spent years translating ancient letters.',
        ),
        (
          'A dedicated student or holder of a scholarship.',
          'Several visiting scholars spoke at the university symposium.',
        ),
      ]),
    ],
    syn: ['academic', 'researcher', 'intellectual'],
    ant: ['novice', 'amateur'],
  ),
  'curriculum': _w(
    'curriculum',
    '/kəˈrɪkjələm/',
    'All the subjects and lessons included in a school or course of study.',
    [
      _m('noun', [
        (
          'The subjects comprising a course of study in a school or college.',
          'The updated curriculum includes coding and communication workshops.',
        ),
      ]),
    ],
    syn: ['syllabus', 'program', 'coursework'],
    ant: ['extracurricular', 'unstructured'],
  ),
  'comprehend': _w(
    'comprehend',
    '/ˌkɒmprɪˈhɛnd/',
    'To fully understand the meaning of something.',
    [
      _m('verb', [
        (
          'Grasp mentally; understand.',
          'Reading slowly helps learners comprehend complex sentences.',
        ),
      ]),
    ],
    syn: ['understand', 'grasp', 'fathom'],
    ant: ['misunderstand', 'confuse'],
  ),
  'mentor': _w(
    'mentor',
    '/ˈmɛntɔːr/',
    'An experienced person who guides, supports, and advises someone learning.',
    [
      _m('noun', [
        (
          'An experienced and trusted adviser.',
          'My first mentor taught me how to present ideas clearly.',
        ),
      ]),
      _m('verb', [
        (
          'Advise or train someone, especially a younger colleague.',
          'Senior engineers mentor new graduates during their first quarter.',
        ),
      ]),
    ],
    syn: ['advisor', 'guide', 'coach'],
    ant: ['novice', 'pupil'],
  ),
  'thesis': _w(
    'thesis',
    '/ˈθiːsɪs/',
    'The main idea you argue in an essay, or a long research paper for a degree.',
    [
      _m('noun', [
        (
          'A statement or theory put forward to be proved or discussed.',
          'State your thesis clearly in the opening paragraph.',
        ),
        (
          'A long essay involving personal research for a university degree.',
          'He defended his master’s thesis in front of the committee.',
        ),
      ]),
    ],
    syn: ['argument', 'proposition', 'dissertation'],
    ant: ['antithesis', 'conjecture'],
  ),
  'syllabus': _w(
    'syllabus',
    '/ˈsɪləbəs/',
    'An outline listing the topics, readings, and schedule for a class.',
    [
      _m('noun', [
        (
          'An outline of the subjects in a course of study or teaching.',
          'Check the syllabus for assignment due dates and grading rules.',
        ),
      ]),
    ],
    syn: ['outline', 'curriculum', 'schedule'],
    ant: ['improvisation', 'omission'],
  ),
  'lecture': _w(
    'lecture',
    '/ˈlɛktʃər/',
    'An educational talk given to a class or audience to teach a subject.',
    [
      _m('noun', [
        (
          'An educational talk to an audience, especially students.',
          'Professor Lin gave an engaging lecture on climate science.',
        ),
      ]),
      _m('verb', [
        (
          'Deliver an educational talk or scold someone at length.',
          'She lectures on linguistics every Tuesday morning.',
        ),
      ]),
    ],
    syn: ['talk', 'lesson', 'seminar'],
    ant: ['silence', 'praise'],
  ),

  // Technology
  'innovation': _w(
    'innovation',
    '/ˌɪnəˈveɪʃən/',
    'A fresh idea, product, or method that solves a problem in a new way.',
    [
      _m('noun', [
        (
          'The introduction of new ideas, methods, or products.',
          'Battery innovation has made electric vehicles travel farther.',
        ),
        (
          'A newly created device or technique.',
          'Voice translation was a major innovation for travelers.',
        ),
      ]),
    ],
    syn: ['invention', 'breakthrough', 'novelty'],
    ant: ['stagnation', 'tradition'],
  ),
  'algorithm': _w(
    'algorithm',
    '/ˈælɡərɪðəm/',
    'A clear step-by-step set of rules a computer follows to solve a problem.',
    [
      _m('noun', [
        (
          'A process or set of rules to be followed in calculations or problem-solving.',
          'The search algorithm ranks the most relevant results first.',
        ),
      ]),
    ],
    syn: ['procedure', 'formula', 'method'],
    ant: ['guesswork', 'chaos'],
  ),
  'interface': _w(
    'interface',
    '/ˈɪntərfeɪs/',
    'The screen, buttons, or connection where a person interacts with a device or program.',
    [
      _m('noun', [
        (
          'A point where two systems, subjects, or users meet and interact.',
          'A clean user interface makes an app effortless to learn.',
        ),
      ]),
      _m('verb', [
        (
          'Connect or interact with another system or person.',
          'The mobile client interfaces securely with the dictionary API.',
        ),
      ]),
    ],
    syn: ['connection', 'layout', 'bridge'],
    ant: ['barrier', 'separation'],
  ),
  'artificial': _w(
    'artificial',
    '/ˌɑːrtɪˈfɪʃəl/',
    'Made by people rather than occurring naturally in the world.',
    [
      _m('adjective', [
        (
          'Made or produced by human beings rather than occurring naturally.',
          'Artificial lighting kept the greenhouse bright during winter.',
        ),
        (
          'Simulated or not genuine.',
          'Artificial intelligence helps detect spelling errors quickly.',
        ),
      ]),
    ],
    syn: ['synthetic', 'manufactured', 'simulated'],
    ant: ['natural', 'genuine'],
  ),
  'automation': _w(
    'automation',
    '/ˌɔːtəˈmeɪʃən/',
    'Using machines or software to perform tasks automatically with less manual work.',
    [
      _m('noun', [
        (
          'The use of largely automatic equipment in a system of manufacturing or software.',
          'Test automation catches regressions before a release.',
        ),
      ]),
    ],
    syn: ['mechanization', 'robotics', 'self-operation'],
    ant: ['manual', 'handwork'],
  ),
  'bandwidth': _w(
    'bandwidth',
    '/ˈbændwɪdθ/',
    'How much data an internet connection can carry, or your mental capacity for tasks.',
    [
      _m('noun', [
        (
          'The capacity for data transfer of an electronic communication system.',
          'Streaming high-definition video requires steady bandwidth.',
        ),
        (
          'Informally, the energy or time available to handle extra work.',
          'I do not have the bandwidth to take on another project this week.',
        ),
      ]),
    ],
    syn: ['capacity', 'throughput', 'headroom'],
    ant: ['bottleneck', 'limit'],
  ),
  'encryption': _w(
    'encryption',
    '/ɪnˈkrɪpʃən/',
    'Scrambling data into a secret code so only authorized people can read it.',
    [
      _m('noun', [
        (
          'The process of converting information or data into a code to prevent unauthorized access.',
          'End-to-end encryption protects private messages in transit.',
        ),
      ]),
    ],
    syn: ['encoding', 'ciphering', 'security'],
    ant: ['decryption', 'exposure'],
  ),
  'scalable': _w(
    'scalable',
    '/ˈskeɪləbəl/',
    'Able to grow smoothly to handle many more users or larger workloads.',
    [
      _m('adjective', [
        (
          'Able to be changed in size or scale without losing performance.',
          'Sharding the offline dictionary by letter makes lookup scalable.',
        ),
      ]),
    ],
    syn: ['expandable', 'adaptable', 'flexible'],
    ant: ['rigid', 'inflexible'],
  ),
  'software': _w(
    'software',
    '/ˈsɔːftwɛr/',
    'The programs and apps that run on a computer or phone.',
    [
      _m('noun', [
        (
          'The programs and operating information used by a computer.',
          'Updating your software keeps bugs and security gaps away.',
        ),
      ]),
    ],
    syn: ['applications', 'programs', 'code'],
    ant: ['hardware', 'machinery'],
  ),
  'analytics': _w(
    'analytics',
    '/ˌænəˈlɪtɪks/',
    'Examining numbers and patterns in data to make smarter decisions.',
    [
      _m('noun', [
        (
          'The systematic computational analysis of data or statistics.',
          'Learning analytics showed which vocabulary topics users practiced most.',
        ),
      ]),
    ],
    syn: ['metrics', 'statistics', 'insights'],
    ant: ['guesswork', 'intuition'],
  ),

  // Business
  'strategy': _w(
    'strategy',
    '/ˈstrætədʒi/',
    'A thoughtful long-term plan for achieving an important goal.',
    [
      _m('noun', [
        (
          'A plan of action designed to achieve a long-term or overall aim.',
          'Our study strategy combines daily reading with weekly quizzes.',
        ),
      ]),
    ],
    syn: ['plan', 'approach', 'blueprint'],
    ant: ['improvisation', 'chance'],
  ),
  'negotiate': _w(
    'negotiate',
    '/nɪˈɡoʊʃieɪt/',
    'To talk through terms with someone until both sides reach an agreement.',
    [
      _m('verb', [
        (
          'Try to reach an agreement or compromise by discussion.',
          'Both companies met to negotiate a fair delivery schedule.',
        ),
        (
          'Find a way over or through an obstacle or difficult route.',
          'Cyclists had to negotiate narrow turns along the coast.',
        ),
      ]),
    ],
    syn: ['bargain', 'mediate', 'discuss'],
    ant: ['refuse', 'dictate'],
  ),
  'revenue': _w(
    'revenue',
    '/ˈrɛvənuː/',
    'The total income a business or organization brings in from sales or services.',
    [
      _m('noun', [
        (
          'Income, especially when of a company or organization and of a substantial nature.',
          'Subscription renewals generated steady annual revenue.',
        ),
      ]),
    ],
    syn: ['income', 'earnings', 'receipts'],
    ant: ['expense', 'loss'],
  ),
  'collaborate': _w(
    'collaborate',
    '/kəˈlæbəreɪt/',
    'To work together with others to build or solve something.',
    [
      _m('verb', [
        (
          'Work jointly on an activity or project.',
          'Designers and engineers collaborate closely to polish the dashboard.',
        ),
      ]),
    ],
    syn: ['cooperate', 'partner', 'team up'],
    ant: ['compete', 'oppose'],
  ),
  'enterprise': _w(
    'enterprise',
    '/ˈɛntərpraɪz/',
    'A bold project or a company built to create products or services.',
    [
      _m('noun', [
        (
          'A project or undertaking, especially a bold or complex one.',
          'Launching a community library was an ambitious enterprise.',
        ),
        (
          'A business or company.',
          'Small enterprises drive innovation in local neighborhoods.',
        ),
      ]),
    ],
    syn: ['venture', 'business', 'undertaking'],
    ant: ['inactivity', 'idleness'],
  ),
  'stakeholder': _w(
    'stakeholder',
    '/ˈsteɪkhoʊldər/',
    'Anyone who has an interest in or is affected by a project or decision.',
    [
      _m('noun', [
        (
          'A person with an interest or concern in something, especially a business.',
          'We shared the rollout timeline with all project stakeholders.',
        ),
      ]),
    ],
    syn: ['participant', 'partner', 'investor'],
    ant: ['outsider', 'bystander'],
  ),
  'forecast': _w(
    'forecast',
    '/ˈfɔːrkæst/',
    'A reasoned prediction of what is likely to happen next, such as weather or sales.',
    [
      _m('verb', [
        (
          'Predict or estimate a future event or trend.',
          'Analysts forecast strong demand during the back-to-school season.',
        ),
      ]),
      _m('noun', [
        (
          'A calculation or estimate of future events.',
          'Check the morning weather forecast before packing.',
        ),
      ]),
    ],
    syn: ['predict', 'estimate', 'projection'],
    ant: ['hindsight', 'record'],
  ),
  'profit': _w(
    'profit',
    '/ˈprɒfɪt/',
    'The money left over after subtracting costs from total sales, or a helpful gain.',
    [
      _m('noun', [
        (
          'A financial gain, especially the difference between amount earned and spent.',
          'The bakery reinvested its profit into a second oven.',
        ),
      ]),
      _m('verb', [
        (
          'Obtain a financial advantage or benefit from something.',
          'Learners profit from reviewing examples aloud.',
        ),
      ]),
    ],
    syn: ['gain', 'earnings', 'benefit'],
    ant: ['loss', 'deficit'],
  ),
  'agenda': _w(
    'agenda',
    '/əˈdʒɛndə/',
    'A list of topics to discuss in order during a meeting.',
    [
      _m('noun', [
        (
          'A list of items to be discussed at a formal meeting.',
          'The first item on our agenda is improving offline search.',
        ),
      ]),
    ],
    syn: ['schedule', 'plan', 'docket'],
    ant: ['improvisation', 'digression'],
  ),
  'milestone': _w(
    'milestone',
    '/ˈmaɪlstoʊn/',
    'An important event or checkpoint showing major progress toward a goal.',
    [
      _m('noun', [
        (
          'An action or event marking a significant change or stage in development.',
          'Releasing version 1.0 was a proud milestone for the team.',
        ),
      ]),
    ],
    syn: ['landmark', 'achievement', 'checkpoint'],
    ant: ['setback', 'stalemate'],
  ),

  // Communication
  'articulate': _w(
    'articulate',
    '/ɑːrˈtɪkjəlɪt/',
    'Able to express thoughts clearly, fluently, and effectively.',
    [
      _m('adjective', [
        (
          'Having or showing the ability to speak fluently and coherently.',
          'She gave an articulate explanation that everyone understood.',
        ),
      ]),
      _m('verb', [
        (
          'Express an idea or feeling fluently and coherently.',
          'Take a moment to articulate your main point.',
        ),
      ]),
    ],
    syn: ['eloquent', 'fluent', 'clear'],
    ant: ['inarticulate', 'hesitant'],
  ),
  'empathy': _w(
    'empathy',
    '/ˈɛmpəθi/',
    'The ability to understand and share how another person feels.',
    [
      _m('noun', [
        (
          'The ability to understand and share the feelings of another.',
          'Listening with empathy turns tense conversations into constructive ones.',
        ),
      ]),
    ],
    syn: ['compassion', 'understanding', 'sympathy'],
    ant: ['indifference', 'apathy'],
  ),
  'persuasive': _w(
    'persuasive',
    '/pərˈsweɪsɪv/',
    'Good at convincing people using clear reasons and examples.',
    [
      _m('adjective', [
        (
          'Good at persuading someone to do or believe something through reasoning.',
          'Real-life examples made his proposal persuasive.',
        ),
      ]),
    ],
    syn: ['convincing', 'compelling', 'influential'],
    ant: ['unconvincing', 'weak'],
  ),
  'converse': _w(
    'converse',
    '/kənˈvɜːrs/',
    'To talk naturally back and forth with someone.',
    [
      _m('verb', [
        (
          'Engage in conversation.',
          'Practicing with friends helps you converse comfortably in English.',
        ),
      ]),
      _m('noun', [
        (
          'A situation, object, or statement that is the reverse of another.',
          'The converse of that statement is not always true.',
        ),
      ]),
    ],
    syn: ['chat', 'discuss', 'talk'],
    ant: ['listen silently', 'ignore'],
  ),
  'clarify': _w(
    'clarify',
    '/ˈklærəfaɪ/',
    'To make an idea or statement clearer and easier to understand.',
    [
      _m('verb', [
        (
          'Make a statement or situation less confused and more clearly comprehensible.',
          'Could you clarify the deadline for the design draft?',
        ),
      ]),
    ],
    syn: ['explain', 'illuminate', 'simplify'],
    ant: ['confuse', 'obscure'],
  ),
  'feedback': _w(
    'feedback',
    '/ˈfiːdbæk/',
    'Helpful comments about how something went so you can improve it.',
    [
      _m('noun', [
        (
          'Information about reactions to a product or performance used for improvement.',
          'Constructive feedback helped polish the presentation.',
        ),
      ]),
    ],
    syn: ['critique', 'input', 'response'],
    ant: ['silence', 'ignorance'],
  ),
  'eloquent': _w(
    'eloquent',
    '/ˈɛləkwənt/',
    'Speaking or writing in a graceful, vivid, and moving way.',
    [
      _m('adjective', [
        (
          'Fluent or persuasive in speaking or writing.',
          'Her eloquent speech inspired every student in the hall.',
        ),
        (
          'Clearly expressing or indicating something.',
          'His grateful smile was more eloquent than words.',
        ),
      ]),
    ],
    syn: ['articulate', 'expressive', 'fluent'],
    ant: ['inarticulate', 'halting'],
  ),
  'rapport': _w(
    'rapport',
    '/ræˈpɔːr/',
    'A warm, trusting connection where people understand each other well.',
    [
      _m('noun', [
        (
          'A close and harmonious relationship in which people understand each other.',
          'Asking thoughtful questions quickly builds rapport with clients.',
        ),
      ]),
    ],
    syn: ['connection', 'harmony', 'bond'],
    ant: ['tension', 'alienation'],
  ),
  'listen': _w(
    'listen',
    '/ˈlɪsən/',
    'To pay close attention to what someone is saying or to a sound.',
    [
      _m('verb', [
        (
          'Give one’s attention to a sound or speaker.',
          'Good communicators listen carefully before responding.',
        ),
        (
          'Take notice of and act on someone’s advice.',
          'I am glad I listened to my mentor’s guidance.',
        ),
      ]),
    ],
    syn: ['hear', 'attend', 'heed'],
    ant: ['ignore', 'disregard'],
  ),
  'concise': _w(
    'concise',
    '/kənˈsaɪs/',
    'Giving complete information clearly in just a few well-chosen words.',
    [
      _m('adjective', [
        (
          'Giving a lot of information clearly and in a few words; brief but comprehensive.',
          'Keep status emails concise so busy teammates can scan them quickly.',
        ),
      ]),
    ],
    syn: ['brief', 'succinct', 'crisp'],
    ant: ['wordy', 'rambling'],
  ),

  // Travel
  'itinerary': _w(
    'itinerary',
    '/aɪˈtɪnərɛri/',
    'A planned schedule of places, routes, and times for a trip.',
    [
      _m('noun', [
        (
          'A planned route or journey, or a travel document recording it.',
          'Our three-day Kyoto itinerary leaves plenty of time for walking.',
        ),
      ]),
    ],
    syn: ['schedule', 'route', 'plan'],
    ant: ['wandering', 'improvisation'],
  ),
  'destination': _w(
    'destination',
    '/ˌdɛstɪˈneɪʃən/',
    'The place you are traveling to.',
    [
      _m('noun', [
        (
          'The place to which someone or something is going or being sent.',
          'We reached our coastal destination just before sunset.',
        ),
      ]),
    ],
    syn: ['goal', 'stop', 'terminus'],
    ant: ['origin', 'departure'],
  ),
  'wanderlust': _w(
    'wanderlust',
    '/ˈwɒndərlʌst/',
    'A strong urge to travel and explore new places around the world.',
    [
      _m('noun', [
        (
          'A strong desire to travel.',
          'Reading travel journals sparked her lifelong wanderlust.',
        ),
      ]),
    ],
    syn: ['itchy feet', 'curiosity', 'restlessness'],
    ant: ['homebody', 'settledness'],
  ),
  'navigate': _w(
    'navigate',
    '/ˈnævɪɡeɪt/',
    'To plan and follow a route from one place to another.',
    [
      _m('verb', [
        (
          'Plan and direct the route or course of a journey.',
          'Offline maps helped us navigate the mountain roads.',
        ),
        (
          'Find one’s way through a complex process or app.',
          'Clear icons make the dashboard easy to navigate.',
        ),
      ]),
    ],
    syn: ['steer', 'guide', 'direct'],
    ant: ['wander', 'lose'],
  ),
  'excursion': _w(
    'excursion',
    '/ɪkˈskɜːrʒən/',
    'A short, enjoyable trip taken for sightseeing or relaxation.',
    [
      _m('noun', [
        (
          'A short journey or trip, especially one taken as a leisure activity.',
          'We booked a boat excursion to see the nearby islands.',
        ),
      ]),
    ],
    syn: ['outing', 'jaunt', 'trip'],
    ant: ['stay', 'residency'],
  ),
  'boarding': _w(
    'boarding',
    '/ˈbɔːrdɪŋ/',
    'Getting onto an airplane, train, bus, or ship before departure.',
    [
      _m('noun', [
        (
          'The process of getting on a plane, ship, or train.',
          'Please keep your passport ready at the boarding gate.',
        ),
      ]),
      _m('adjective', [
        (
          'Relating to staying at a school or lodging with meals provided.',
          'He attended a boarding school in the hills.',
        ),
      ]),
    ],
    syn: ['embarking', 'entering', 'loading'],
    ant: ['disembarking', 'alighting'],
  ),
  'customs': _w(
    'customs',
    '/ˈkʌstəmz/',
    'The border checkpoint where travelers’ bags and goods are inspected, or local traditions.',
    [
      _m('noun', [
        (
          'The official department that collects duties and checks baggage at a border.',
          'Clearing customs took less than fifteen minutes.',
        ),
        (
          'Traditional ways of behaving in a culture or society.',
          'Learning local customs shows respect when visiting a new country.',
        ),
      ]),
    ],
    syn: ['immigration', 'traditions', 'practices'],
    ant: ['innovation', 'novelty'],
  ),
  'souvenir': _w(
    'souvenir',
    '/ˌsuːvəˈnɪər/',
    'A small keepsake you bring home to remember a trip or special place.',
    [
      _m('noun', [
        (
          'A thing that is kept as a reminder of a person, place, or event.',
          'I picked up a hand-painted mug as a souvenir from Lisbon.',
        ),
      ]),
    ],
    syn: ['keepsake', 'memento', 'token'],
    ant: ['discard', 'throwaway'],
  ),
  'landmark': _w(
    'landmark',
    '/ˈlændmɑːrk/',
    'A famous or easily recognizable building or natural sight, or a major turning point.',
    [
      _m('noun', [
        (
          'An object or feature of a landscape or town easily seen and recognized.',
          'Turn right at the stone fountain landmark.',
        ),
        (
          'An event marking an important stage or turning point.',
          'The treaty was a landmark in international cooperation.',
        ),
      ]),
    ],
    syn: ['monument', 'beacon', 'milestone'],
    ant: ['obscurity', 'eye-sore'],
  ),
  'hospitality': _w(
    'hospitality',
    '/ˌhɒspɪˈtælɪti/',
    'Warm, friendly, and generous care shown to guests and visitors.',
    [
      _m('noun', [
        (
          'The friendly and generous reception and entertainment of guests or strangers.',
          'We will never forget the warm hospitality of our hosts.',
        ),
      ]),
    ],
    syn: ['warmth', 'generosity', 'welcome'],
    ant: ['hostility', 'coldness'],
  ),

  // Emotions
  'gratitude': _w(
    'gratitude',
    '/ˈɡrætɪtjuːd/',
    'A warm feeling of thankfulness for kindness or good things in your life.',
    [
      _m('noun', [
        (
          'The quality of being thankful; readiness to show appreciation.',
          'She wrote a handwritten note to express her gratitude.',
        ),
      ]),
    ],
    syn: ['thankfulness', 'appreciation', 'gratefulness'],
    ant: ['ingratitude', 'resentment'],
  ),
  'resilient': _w(
    'resilient',
    '/rɪˈzɪliənt/',
    'Able to bounce back quickly after difficulties, setbacks, or stress.',
    [
      _m('adjective', [
        (
          'Able to withstand or recover quickly from difficult conditions.',
          'Resilient learners treat mistakes as stepping stones.',
        ),
        (
          'Able to spring back into shape after bending or stretching.',
          'Bamboo is lightweight yet remarkably resilient.',
        ),
      ]),
    ],
    syn: ['adaptable', 'tough', 'buoyant'],
    ant: ['fragile', 'brittle'],
  ),
  'serenity': _w(
    'serenity',
    '/səˈrɛnɪti/',
    'A state of peaceful, untroubled calm.',
    [
      _m('noun', [
        (
          'The state of being calm, peaceful, and untroubled.',
          'Walking by the lake at dawn filled her with serenity.',
        ),
      ]),
    ],
    syn: ['calmness', 'tranquility', 'peace'],
    ant: ['agitation', 'turmoil'],
  ),
  'elated': _w(
    'elated',
    '/ɪˈleɪtɪd/',
    'Extremely happy, proud, and excited about something good.',
    [
      _m('adjective', [
        (
          'Ecstatically happy and joyful.',
          'He felt elated after passing the final interview.',
        ),
      ]),
    ],
    syn: ['overjoyed', 'thrilled', 'jubilant'],
    ant: ['dejected', 'crestfallen'],
  ),
  'compassion': _w(
    'compassion',
    '/kəmˈpæʃən/',
    'Deep care for someone who is struggling, paired with a wish to help.',
    [
      _m('noun', [
        (
          'Sympathetic pity and concern for the sufferings or misfortunes of others.',
          'Volunteers treated every newcomer with kindness and compassion.',
        ),
      ]),
    ],
    syn: ['kindness', 'empathy', 'mercy'],
    ant: ['cruelty', 'indifference'],
  ),
  'optimism': _w(
    'optimism',
    '/ˈɒptɪmɪzəm/',
    'Hopeful confidence that good things can happen and challenges can be solved.',
    [
      _m('noun', [
        (
          'Hopefulness and confidence about the future or successful outcome.',
          'Her quiet optimism lifted the entire team during crunch time.',
        ),
      ]),
    ],
    syn: ['hopefulness', 'positivity', 'confidence'],
    ant: ['pessimism', 'despair'],
  ),
  'anxious': _w(
    'anxious',
    '/ˈæŋkʃəs/',
    'Feeling worried, nervous, or uneasy about something uncertain.',
    [
      _m('adjective', [
        (
          'Experiencing worry, unease, or nervousness, typically about an imminent event.',
          'It is normal to feel a bit anxious before giving your first speech.',
        ),
        (
          'Eager to do something.',
          'They were anxious to hear the competition results.',
        ),
      ]),
    ],
    syn: ['worried', 'nervous', 'uneasy'],
    ant: ['calm', 'serene'],
  ),
  'confident': _w(
    'confident',
    '/ˈkɒnfɪdənt/',
    'Sure of yourself and trusting in your abilities or preparation.',
    [
      _m('adjective', [
        (
          'Feeling or showing confidence in oneself or one’s abilities.',
          'Daily practice made him confident when speaking in meetings.',
        ),
        (
          'Feeling certain about something.',
          'We are confident the update will ship on schedule.',
        ),
      ]),
    ],
    syn: ['self-assured', 'certain', 'poised'],
    ant: ['insecure', 'doubtful'],
  ),
  'nostalgia': _w(
    'nostalgia',
    '/nɒˈstældʒə/',
    'A warm, slightly bittersweet longing for happy memories from the past.',
    [
      _m('noun', [
        (
          'A sentimental longing or wistful affection for the past.',
          'Smelling fresh rain on summer pavement brought a wave of nostalgia.',
        ),
      ]),
    ],
    syn: ['reminiscence', 'wistfulness', 'longing'],
    ant: ['indifference', 'forgetfulness'],
  ),
  'relief': _w(
    'relief',
    '/rɪˈliːf/',
    'The comforting feeling when worry, stress, or pain suddenly lifts.',
    [
      _m('noun', [
        (
          'A feeling of reassurance and relaxation following release from anxiety or distress.',
          'Finding my lost keys brought immediate relief.',
        ),
        (
          'Assistance, especially food, money, or shelter, given to those in need.',
          'Relief supplies arrived by sunrise.',
        ),
      ]),
    ],
    syn: ['reassurance', 'comfort', 'ease'],
    ant: ['anxiety', 'distress'],
  ),

  // Professional English
  'proactive': _w(
    'proactive',
    '/proʊˈæktɪv/',
    'Taking action early to prevent problems instead of waiting to react.',
    [
      _m('adjective', [
        (
          'Creating or controlling a situation rather than just responding to it.',
          'A proactive update alerted the client before the delay occurred.',
        ),
      ]),
    ],
    syn: ['enterprising', 'foresighted', 'driven'],
    ant: ['reactive', 'passive'],
  ),
  'deadline': _w(
    'deadline',
    '/ˈdɛdlaɪn/',
    'The latest time or date by which a task must be finished.',
    [
      _m('noun', [
        (
          'The latest time or date by which something should be completed.',
          'We submitted the application two days ahead of the deadline.',
        ),
      ]),
    ],
    syn: ['cutoff', 'due date', 'target'],
    ant: ['extension', 'delay'],
  ),
  'expertise': _w(
    'expertise',
    '/ˌɛkspɜːrˈtiːz/',
    'Deep skill and practical knowledge gained through study and experience.',
    [
      _m('noun', [
        (
          'Expert skill or knowledge in a particular field.',
          'Her UX expertise turned a cluttered form into an intuitive flow.',
        ),
      ]),
    ],
    syn: ['mastery', 'proficiency', 'skill'],
    ant: ['inexperience', 'amateurism'],
  ),
  'delegate': _w(
    'delegate',
    '/ˈdɛlɪɡeɪt/',
    'To assign a task or responsibility to someone else on your team.',
    [
      _m('verb', [
        (
          'Entrust a task or responsibility to another person, typically a junior colleague.',
          'Great managers know when to delegate and trust their team.',
        ),
      ]),
      _m('noun', [
        (
          'A person sent or authorized to represent others at a conference.',
          'Each region sent two delegates to the summit.',
        ),
      ]),
    ],
    syn: ['assign', 'entrust', 'empower'],
    ant: ['hoard', 'monopolize'],
  ),
  'integrity': _w(
    'integrity',
    '/ɪnˈtɛɡrɪti/',
    'Being honest and sticking to strong moral principles even when no one watches.',
    [
      _m('noun', [
        (
          'The quality of being honest and having strong moral principles.',
          'Teammates respected his integrity and transparency.',
        ),
        (
          'The state of being whole and undivided.',
          'Backup checks verify data integrity.',
        ),
      ]),
    ],
    syn: ['honesty', 'probity', 'uprightness'],
    ant: ['dishonesty', 'deceit'],
  ),
  'initiative': _w(
    'initiative',
    '/ɪˈnɪʃətɪv/',
    'The willingness to step up and act independently without needing to be told.',
    [
      _m('noun', [
        (
          'The ability to assess and initiate things independently.',
          'She showed real initiative by documenting the onboarding guide.',
        ),
        (
          'An introductory act or fresh strategy intended to solve a problem.',
          'The green campus initiative cut paper waste in half.',
        ),
      ]),
    ],
    syn: ['enterprise', 'drive', 'resourcefulness'],
    ant: ['apathy', 'hesitation'],
  ),
  'diplomatic': _w(
    'diplomatic',
    '/ˌdɪpləˈmætɪk/',
    'Handling sensitive conversations tactfully without hurting feelings.',
    [
      _m('adjective', [
        (
          'Having or showing an ability to deal with people in a sensitive and tactful way.',
          'He gave a diplomatic response that kept both teams aligned.',
        ),
        (
          'Relating to diplomacy between nations.',
          'Diplomatic talks resumed on Monday.',
        ),
      ]),
    ],
    syn: ['tactful', 'gracious', 'polite'],
    ant: ['blunt', 'tactless'],
  ),
  'deliverable': _w(
    'deliverable',
    '/dɪˈlɪvərəbəl/',
    'A tangible piece of work—like a report, design, or app—promised to a client or team.',
    [
      _m('noun', [
        (
          'A tangible or intangible good or service produced as a result of a project.',
          'Our Friday deliverable is a tested Android APK.',
        ),
      ]),
      _m('adjective', [
        (
          'Able to be delivered or handed over.',
          'Ensure every milestone has measurable, deliverable outcomes.',
        ),
      ]),
    ],
    syn: ['output', 'product', 'result'],
    ant: ['promise', 'placeholder'],
  ),
  'accountable': _w(
    'accountable',
    '/əˈkaʊntəbəl/',
    'Willing to take ownership and answer for your decisions and work.',
    [
      _m('adjective', [
        (
          'Required or expected to justify actions or decisions; responsible.',
          'Clear owners keep every project accountable.',
        ),
      ]),
    ],
    syn: ['responsible', 'answerable', 'reliable'],
    ant: ['unaccountable', 'irresponsible'],
  ),

  // Additional Daily Words
  'serendipity': _w(
    'serendipity',
    '/ˌsɛrənˈdɪpɪti/',
    'Happy luck—finding something wonderful when you were not even looking for it.',
    [
      _m('noun', [
        (
          'The occurrence and development of events by chance in a happy or beneficial way.',
          'Meeting my future co-founder at a rainy bus stop was pure serendipity.',
        ),
      ]),
    ],
    syn: ['fortune', 'luck', 'happy accident'],
    ant: ['misfortune', 'design'],
  ),
  'vibrant': _w(
    'vibrant',
    '/ˈvaɪbrənt/',
    'Full of bright energy, color, and life.',
    [
      _m('adjective', [
        (
          'Full of energy and enthusiasm.',
          'The neighborhood has a vibrant community market on Sundays.',
        ),
        (
          'Bright and striking in color.',
          'Vibrant teal highlights make the buttons pop.',
        ),
      ]),
    ],
    syn: ['lively', 'energetic', 'vivid'],
    ant: ['dull', 'lifeless'],
  ),
  'meticulous': _w(
    'meticulous',
    '/məˈtɪkjələs/',
    'Showing great care and attention to every small detail.',
    [
      _m('adjective', [
        (
          'Showing great attention to detail; very careful and precise.',
          'Her meticulous notes made reviewing before exams effortless.',
        ),
      ]),
    ],
    syn: ['thorough', 'precise', 'scrupulous'],
    ant: ['careless', 'sloppy'],
  ),
  'pragmatic': _w(
    'pragmatic',
    '/præɡˈmætɪk/',
    'Focused on practical, realistic solutions that actually work.',
    [
      _m('adjective', [
        (
          'Dealing with things sensibly and realistically based on practical considerations.',
          'They took a pragmatic approach by shipping core features first.',
        ),
      ]),
    ],
    syn: ['practical', 'realistic', 'sensible'],
    ant: ['impractical', 'idealistic'],
  ),
  'diligent': _w(
    'diligent',
    '/ˈdɪlɪdʒənt/',
    'Steady, hardworking, and careful in everything you do.',
    [
      _m('adjective', [
        (
          'Having or showing care and conscientiousness in one’s work or duties.',
          'Diligent daily practice builds lasting fluency.',
        ),
      ]),
    ],
    syn: ['industrious', 'conscientious', 'dedicated'],
    ant: ['lazy', 'negligent'],
  ),
  'persevere': _w(
    'persevere',
    '/ˌpɜːrsəˈvɪər/',
    'To keep going patiently even when a task is slow or difficult.',
    [
      _m('verb', [
        (
          'Continue in a course of action even in the face of difficulty.',
          'If pronunciation feels tricky at first, persevere—your ear adapts fast.',
        ),
      ]),
    ],
    syn: ['persist', 'endure', 'press on'],
    ant: ['quit', 'surrender'],
  ),
  'candid': _w(
    'candid',
    '/ˈkændɪd/',
    'Open, truthful, and straightforward without hiding what you mean.',
    [
      _m('adjective', [
        (
          'Truthful and straightforward; frank.',
          'Thank you for your candid feedback on the draft.',
        ),
        (
          'Of a photograph, taken informally without the subject posing.',
          'My favorite photos from the wedding are the candid ones.',
        ),
      ]),
    ],
    syn: ['frank', 'honest', 'direct'],
    ant: ['guarded', 'evasive'],
  ),
  'clarity': _w(
    'clarity',
    '/ˈklærɪti/',
    'The quality of being easy to see, hear, or understand without confusion.',
    [
      _m('noun', [
        (
          'The quality of being coherent and intelligible.',
          'Simple examples bring clarity to unfamiliar words.',
        ),
        (
          'The quality of transparency or purity in sound or image.',
          'The recording had crystal-clear audio clarity.',
        ),
      ]),
    ],
    syn: ['clearness', 'lucidity', 'precision'],
    ant: ['ambiguity', 'vagueness'],
  ),
  'versatile': _w(
    'versatile',
    '/ˈvɜːrsətaɪl/',
    'Able to adapt easily to many different tasks or uses.',
    [
      _m('adjective', [
        (
          'Able to adapt or be adapted to many different functions or activities.',
          'A versatile vocabulary lets you shift smoothly from casual chats to presentations.',
        ),
      ]),
    ],
    syn: ['adaptable', 'flexible', 'multitalented'],
    ant: ['inflexible', 'limited'],
  ),
  'tenacious': _w(
    'tenacious',
    '/təˈneɪʃəs/',
    'Determined and holding firmly to a goal without giving up.',
    [
      _m('adjective', [
        (
          'Tending to keep a firm hold of something; persistent and determined.',
          'Her tenacious curiosity led her to uncover the bug.',
        ),
      ]),
    ],
    syn: ['persistent', 'determined', 'resolute'],
    ant: ['irresolute', 'yielding'],
  ),
  'harmonious': _w(
    'harmonious',
    '/hɑːrˈmoʊniəs/',
    'Working or fitting together smoothly in peace and balance.',
    [
      _m('adjective', [
        (
          'Forming a pleasing or consistent whole; free from disagreement.',
          'Clear communication fosters a harmonious team culture.',
        ),
      ]),
    ],
    syn: ['balanced', 'peaceful', 'cooperative'],
    ant: ['discordant', 'hostile'],
  ),
  'insightful': _w(
    'insightful',
    '/ˈɪnsaɪtfəl/',
    'Showing a deep, clear understanding of a person or situation.',
    [
      _m('adjective', [
        (
          'Having or showing an accurate and deep understanding; perceptive.',
          'She asked an insightful question that shifted the whole discussion.',
        ),
      ]),
    ],
    syn: ['perceptive', 'astute', 'discerning'],
    ant: ['shallow', 'unobservant'],
  ),
  'authentic': _w(
    'authentic',
    '/ɔːˈθɛntɪk/',
    'Real, genuine, and true to yourself rather than fake or copied.',
    [
      _m('adjective', [
        (
          'Of undisputed origin; genuine and honest.',
          'Listeners connect immediately with an authentic speaking voice.',
        ),
      ]),
    ],
    syn: ['genuine', 'real', 'sincere'],
    ant: ['fake', 'artificial'],
  ),
  'resourceful': _w(
    'resourceful',
    '/rɪˈsɔːrsfəl/',
    'Quick and clever at finding practical ways to solve problems.',
    [
      _m('adjective', [
        (
          'Having the ability to find quick and clever ways to overcome difficulties.',
          'Resourceful travelers always keep offline maps ready.',
        ),
      ]),
    ],
    syn: ['inventive', 'capable', 'ingenious'],
    ant: ['helpless', 'unimaginative'],
  ),
  'lucid': _w(
    'lucid',
    '/ˈluːsɪd/',
    'Expressed clearly so anyone can follow along right away.',
    [
      _m('adjective', [
        (
          'Expressed clearly; easy to understand.',
          'The guide gives a lucid overview of everyday idioms.',
        ),
      ]),
    ],
    syn: ['clear', 'intelligible', 'coherent'],
    ant: ['obscure', 'muddled'],
  ),
  'steadfast': _w(
    'steadfast',
    '/ˈstɛdfæst/',
    'Firm, loyal, and unwavering in your commitment.',
    [
      _m('adjective', [
        (
          'Resolutely or dutifully firm and unwavering.',
          'Steadfast effort over months produces real progress.',
        ),
      ]),
    ],
    syn: ['loyal', 'faithful', 'unwavering'],
    ant: ['fickle', 'wavering'],
  ),
  'inventive': _w(
    'inventive',
    '/ɪnˈvɛntɪv/',
    'Good at thinking up fresh, creative ideas or clever fixes.',
    [
      _m('adjective', [
        (
          'Having the ability to create or design new things or think originally.',
          'Teachers use inventive games to make vocabulary memorable.',
        ),
      ]),
    ],
    syn: ['creative', 'imaginative', 'original'],
    ant: ['unoriginal', 'conventional'],
  ),
  'courteous': _w(
    'courteous',
    '/ˈkɜːrtiəs/',
    'Polite, respectful, and considerate toward others.',
    [
      _m('adjective', [
        (
          'Polite, respectful, or considerate in manner.',
          'A courteous greeting sets a friendly tone from the start.',
        ),
      ]),
    ],
    syn: ['polite', 'gracious', 'respectful'],
    ant: ['rude', 'impolite'],
  ),
  'ambitious': _w(
    'ambitious',
    '/æmˈbɪʃəs/',
    'Having big goals and strong drive to achieve them.',
    [
      _m('adjective', [
        (
          'Having or showing a strong desire and determination to succeed.',
          'Learning ten new words a week is an ambitious yet realistic goal.',
        ),
      ]),
    ],
    syn: ['driven', 'aspiring', 'determined'],
    ant: ['unambitious', 'complacent'],
  ),
  'coherent': _w(
    'coherent',
    '/koʊˈhɪərənt/',
    'Logical, connected, and easy to follow from start to finish.',
    [
      _m('adjective', [
        (
          'Logical and consistent; easy to understand.',
          'An outline turns scattered thoughts into a coherent essay.',
        ),
      ]),
    ],
    syn: ['logical', 'consistent', 'clear'],
    ant: ['incoherent', 'disjointed'],
  ),
  'composed': _w(
    'composed',
    '/kəmˈpoʊzd/',
    'Calm and in control of your feelings, even in stressful moments.',
    [
      _m('adjective', [
        (
          'Having one’s feelings and expression under control; calm.',
          'She stayed composed throughout the tough interview questions.',
        ),
      ]),
    ],
    syn: ['calm', 'poised', 'collected'],
    ant: ['flustered', 'agitated'],
  ),
  'mindful': _w(
    'mindful',
    '/ˈmaɪndfəl/',
    'Thoughtfully aware of the present moment or of how your actions affect others.',
    [
      _m('adjective', [
        (
          'Conscious or aware of something; paying calm attention.',
          'Be mindful of your tone when sending urgent messages.',
        ),
      ]),
    ],
    syn: ['attentive', 'aware', 'considerate'],
    ant: ['heedless', 'careless'],
  ),
};
