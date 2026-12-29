class ConversationReply {
  const ConversationReply({
    required this.text,
    required this.isNatural,
    required this.feedback,
  });

  final String text;
  final bool isNatural;
  final String feedback;
}

class ConversationTurn {
  const ConversationTurn({
    required this.speaker,
    required this.line,
    required this.keyPhrase,
    required this.tip,
    required this.replies,
  });

  final String speaker;
  final String line;
  final String keyPhrase;
  final String tip;
  final List<ConversationReply> replies;
}

class ConversationScenario {
  const ConversationScenario({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.turns,
  });

  final String title;
  final String subtitle;
  final String icon;
  final List<ConversationTurn> turns;
}

const conversationScenarios = [
  ConversationScenario(
    title: 'Ordering at a café',
    subtitle: 'Polite requests and everyday choices',
    icon: '☕',
    turns: [
      ConversationTurn(
        speaker: 'Barista',
        line: 'Good morning! What can I get for you today?',
        keyPhrase: 'What can I get for you?',
        tip: 'A friendly, standard way to ask for an order.',
        replies: [
          ConversationReply(
            text: 'Could I have a latte, please?',
            isNatural: true,
            feedback: 'Polite and natural. “Could I have…” is great for requests.',
          ),
          ConversationReply(
            text: 'Give me coffee now.',
            isNatural: false,
            feedback: 'Too direct. Add “please” and use “Could I have…” to sound polite.',
          ),
          ConversationReply(
            text: 'I am a latte.',
            isNatural: false,
            feedback: 'Use “Could I have…” or “I’d like…” to order something.',
          ),
        ],
      ),
      ConversationTurn(
        speaker: 'Barista',
        line: 'Would you like that hot or iced?',
        keyPhrase: 'Would you like…?',
        tip: 'A polite way to offer a choice.',
        replies: [
          ConversationReply(
            text: 'Hot, please. Could I also have a croissant?',
            isNatural: true,
            feedback: 'Excellent! “Could I also have…” adds another item smoothly.',
          ),
          ConversationReply(
            text: 'Yes, I like it.',
            isNatural: false,
            feedback: 'It does not answer the choice. Say “Hot, please” or “Iced, please.”',
          ),
          ConversationReply(
            text: 'No, hot bad.',
            isNatural: false,
            feedback: 'Try: “I’d prefer hot, please.”',
          ),
        ],
      ),
      ConversationTurn(
        speaker: 'Barista',
        line: 'Anything else? That comes to £5.40.',
        keyPhrase: 'Anything else?',
        tip: 'Used before finishing an order or payment.',
        replies: [
          ConversationReply(
            text: 'That’s all, thanks. Here’s my card.',
            isNatural: true,
            feedback: 'Perfect. “That’s all, thanks” closes the order politely.',
          ),
          ConversationReply(
            text: 'Yes, give me everything.',
            isNatural: false,
            feedback: 'Unclear. Specify an item, or say “That’s all, thanks.”',
          ),
          ConversationReply(
            text: 'Wait.',
            isNatural: false,
            feedback: 'Try a complete phrase like “Just a moment, please.”',
          ),
        ],
      ),
    ],
  ),
  ConversationScenario(
    title: 'Meeting a new colleague',
    subtitle: 'Introductions and small talk at work',
    icon: '🤝',
    turns: [
      ConversationTurn(
        speaker: 'Colleague',
        line: 'Hi, I don’t think we’ve met. I’m Maya from the design team.',
        keyPhrase: 'I don’t think we’ve met',
        tip: 'A polite way to start an introduction.',
        replies: [
          ConversationReply(
            text: 'Nice to meet you, Maya! I’m Sam. I work in marketing.',
            isNatural: true,
            feedback: 'Warm and complete: greeting, name, and role.',
          ),
          ConversationReply(
            text: 'Who are you?',
            isNatural: false,
            feedback: 'Can sound abrupt. “Nice to meet you” is friendlier.',
          ),
          ConversationReply(
            text: 'Fine, thank you.',
            isNatural: false,
            feedback: 'That answers “How are you?”, not an introduction.',
          ),
        ],
      ),
      ConversationTurn(
        speaker: 'Maya',
        line: 'How are you finding the team so far?',
        keyPhrase: 'How are you finding…?',
        tip: 'A natural way to ask about someone’s experience.',
        replies: [
          ConversationReply(
            text: 'Everyone has been really welcoming. Thanks for asking!',
            isNatural: true,
            feedback: 'Great use of the present perfect and a friendly thanks.',
          ),
          ConversationReply(
            text: 'I find team yes.',
            isNatural: false,
            feedback: 'Try: “I’m finding it really friendly so far.”',
          ),
          ConversationReply(
            text: 'The bus was late.',
            isNatural: false,
            feedback: 'Answer the question about the team, not the commute.',
          ),
        ],
      ),
      ConversationTurn(
        speaker: 'Maya',
        line: 'Would you like to grab a coffee after the meeting?',
        keyPhrase: 'Would you like to…?',
        tip: 'A casual, polite invitation.',
        replies: [
          ConversationReply(
            text: 'That sounds lovely. Around three?',
            isNatural: true,
            feedback: 'Enthusiastic and clear. Suggesting a time keeps it moving.',
          ),
          ConversationReply(
            text: 'Coffee is bad for me.',
            isNatural: false,
            feedback: 'Polite alternative: “I’ll pass on coffee, but thanks for asking!”',
          ),
          ConversationReply(
            text: 'Meeting is tomorrow.',
            isNatural: false,
            feedback: 'The meeting is today; respond to the invitation itself.',
          ),
        ],
      ),
    ],
  ),
  ConversationScenario(
    title: 'Asking for directions',
    subtitle: 'Navigate a new city with confidence',
    icon: '🧭',
    turns: [
      ConversationTurn(
        speaker: 'Local',
        line: 'Excuse me, are you looking for something?',
        keyPhrase: 'Are you looking for…?',
        tip: 'A helpful way to offer assistance.',
        replies: [
          ConversationReply(
            text: 'Yes, could you tell me how to get to the train station?',
            isNatural: true,
            feedback: 'Clear and polite. “How to get to…” is very useful.',
          ),
          ConversationReply(
            text: 'Train station where?',
            isNatural: false,
            feedback: 'Try: “Is the train station near here?”',
          ),
          ConversationReply(
            text: 'No, I am looking nothing.',
            isNatural: false,
            feedback: 'Say “Yes, please” and then ask your question.',
          ),
        ],
      ),
      ConversationTurn(
        speaker: 'Local',
        line: 'Sure. Go straight for two blocks, then turn left at the corner.',
        keyPhrase: 'Go straight / turn left',
        tip: 'Common directions; “block” means a city segment.',
        replies: [
          ConversationReply(
            text: 'So, straight ahead and left at the corner. Is it far?',
            isNatural: true,
            feedback: 'Repeating directions confirms you understood, and “Is it far?” is natural.',
          ),
          ConversationReply(
            text: 'Turn right?',
            isNatural: false,
            feedback: 'They said left. Repeating helps avoid a wrong turn.',
          ),
          ConversationReply(
            text: 'I do not understand taxi.',
            isNatural: false,
            feedback: 'Try: “Sorry, could you repeat that a little slower?”',
          ),
        ],
      ),
      ConversationTurn(
        speaker: 'Local',
        line: 'No, it’s about five minutes on foot. You’ll see the signs.',
        keyPhrase: 'on foot',
        tip: 'Means walking, rather than by bus or car.',
        replies: [
          ConversationReply(
            text: 'Perfect, thank you so much for your help!',
            isNatural: true,
            feedback: 'Polite and appreciative—a great way to end.',
          ),
          ConversationReply(
            text: 'Give me your foot.',
            isNatural: false,
            feedback: '“On foot” is an idiom meaning walking, not someone’s foot.',
          ),
          ConversationReply(
            text: 'Five minutes by train.',
            isNatural: false,
            feedback: 'They said five minutes on foot, meaning walking.',
          ),
        ],
      ),
    ],
  ),
  ConversationScenario(
    title: 'Job interview',
    subtitle: 'Talk about your strengths clearly',
    icon: '💼',
    turns: [
      ConversationTurn(
        speaker: 'Interviewer',
        line: 'Thanks for coming in. Could you tell me a little about yourself?',
        keyPhrase: 'Tell me about yourself',
        tip: 'Give a short, relevant summary of your experience.',
        replies: [
          ConversationReply(
            text: 'Of course. I’m a graphic designer with three years of experience in branding.',
            isNatural: true,
            feedback: 'Focused, confident, and directly relevant to the role.',
          ),
          ConversationReply(
            text: 'I like movies and pizza.',
            isNatural: false,
            feedback: 'Keep it professional and connected to the job.',
          ),
          ConversationReply(
            text: 'My name is yes.',
            isNatural: false,
            feedback: 'Start with your role and experience: “I’m a…”',
          ),
        ],
      ),
      ConversationTurn(
        speaker: 'Interviewer',
        line: 'What would you say is your greatest strength?',
        keyPhrase: 'greatest strength',
        tip: 'A specific strength with a short example sounds convincing.',
        replies: [
          ConversationReply(
            text: 'I’m proactive. On my last project, I spotted a delay early and proposed a fix.',
            isNatural: true,
            feedback: 'Strong answer: clear trait plus a real example.',
          ),
          ConversationReply(
            text: 'I work too much.',
            isNatural: false,
            feedback: 'Frame it as a positive habit and give an example.',
          ),
          ConversationReply(
            text: 'Strength is good.',
            isNatural: false,
            feedback: 'Name a specific skill such as collaboration or problem-solving.',
          ),
        ],
      ),
      ConversationTurn(
        speaker: 'Interviewer',
        line: 'Do you have any questions for us?',
        keyPhrase: 'Do you have any questions?',
        tip: 'Asking a thoughtful question shows genuine interest.',
        replies: [
          ConversationReply(
            text: 'Yes, what does a typical first month look like in this role?',
            isNatural: true,
            feedback: 'Excellent—specific and shows you are thinking ahead.',
          ),
          ConversationReply(
            text: 'No, no questions.',
            isNatural: false,
            feedback: 'It is better to ask at least one informed question.',
          ),
          ConversationReply(
            text: 'How much is the salary?',
            isNatural: false,
            feedback: 'Save salary details for later; ask about the work first.',
          ),
        ],
      ),
    ],
  ),
  ConversationScenario(
    title: 'Making plans with a friend',
    subtitle: 'Suggest, agree and reschedule politely',
    icon: '📅',
    turns: [
      ConversationTurn(
        speaker: 'Friend',
        line: 'Are you free this weekend? We could go to the new exhibit.',
        keyPhrase: 'Are you free…?',
        tip: 'A casual way to check someone’s availability.',
        replies: [
          ConversationReply(
            text: 'Saturday sounds great! What time were you thinking?',
            isNatural: true,
            feedback: 'Enthusiastic, and asking about time keeps the plan concrete.',
          ),
          ConversationReply(
            text: 'Weekend is existing.',
            isNatural: false,
            feedback: 'Say “Yes, I’m free on Saturday” or suggest another day.',
          ),
          ConversationReply(
            text: 'I never go to exhibits.',
            isNatural: false,
            feedback: 'Polite alternative: “I’m not into exhibits, but I’d love to meet for coffee.”',
          ),
        ],
      ),
      ConversationTurn(
        speaker: 'Friend',
        line: 'How about Saturday at 2 pm outside the museum?',
        keyPhrase: 'How about…?',
        tip: 'Used to suggest a time or place.',
        replies: [
          ConversationReply(
            text: 'That works for me. See you at 2!',
            isNatural: true,
            feedback: '“That works for me” is a natural way to agree.',
          ),
          ConversationReply(
            text: 'Yes, maybe, perhaps.',
            isNatural: false,
            feedback: 'Be clear: “That works” or “Could we do 3 instead?”',
          ),
          ConversationReply(
            text: 'Two is a number.',
            isNatural: false,
            feedback: 'Confirm the plan: “2 pm sounds perfect.”',
          ),
        ],
      ),
      ConversationTurn(
        speaker: 'Friend',
        line: 'Great! I’ll text you if anything changes.',
        keyPhrase: 'if anything changes',
        tip: 'Means “if the plan needs to be updated”.',
        replies: [
          ConversationReply(
            text: 'Sure, thanks for letting me know in advance.',
            isNatural: true,
            feedback: 'Polite and shows appreciation for the heads-up.',
          ),
          ConversationReply(
            text: 'Change is scary.',
            isNatural: false,
            feedback: 'Here “changes” means schedule updates, not something frightening.',
          ),
          ConversationReply(
            text: 'Do not text me.',
            isNatural: false,
            feedback: 'Say “Sounds good, talk soon!” to close warmly.',
          ),
        ],
      ),
    ],
  ),
  ConversationScenario(
    title: 'At the airport',
    subtitle: 'Check-in, boarding and helpful questions',
    icon: '✈️',
    turns: [
      ConversationTurn(
        speaker: 'Agent',
        line: 'Good afternoon. May I see your passport and booking reference?',
        keyPhrase: 'May I see…?',
        tip: 'A formal, polite request for a document.',
        replies: [
          ConversationReply(
            text: 'Of course, here you are.',
            isNatural: true,
            feedback: '“Here you are” is the natural phrase when handing something over.',
          ),
          ConversationReply(
            text: 'Passport is here somewhere.',
            isNatural: false,
            feedback: 'Be prepared and say “Of course, here you are.”',
          ),
          ConversationReply(
            text: 'Booking reference? What is that?',
            isNatural: false,
            feedback: 'It is the code on your ticket. You can ask: “Where can I find it?”',
          ),
        ],
      ),
      ConversationTurn(
        speaker: 'Agent',
        line: 'I’ve checked you in. Would you like a window or an aisle seat?',
        keyPhrase: 'window or aisle seat',
        tip: '“Aisle” is the seat next to the walkway; “window” is beside the window.',
        replies: [
          ConversationReply(
            text: 'A window seat, please. Is there extra legroom?',
            isNatural: true,
            feedback: 'Clear choice plus a useful follow-up question.',
          ),
          ConversationReply(
            text: 'I want the road seat.',
            isNatural: false,
            feedback: 'The walkway seat is called an “aisle seat.”',
          ),
          ConversationReply(
            text: 'Seat yes.',
            isNatural: false,
            feedback: 'Say “A window seat, please” or “An aisle seat, please.”',
          ),
        ],
      ),
      ConversationTurn(
        speaker: 'Agent',
        line: 'Your gate is B12 and boarding starts at 4:30.',
        keyPhrase: 'boarding starts',
        tip: '“Boarding” means getting on the plane.',
        replies: [
          ConversationReply(
            text: 'Thank you. Just to confirm, gate B12 at 4:30?',
            isNatural: true,
            feedback: 'Confirming key details is a smart travel habit.',
          ),
          ConversationReply(
            text: 'Board is a wood plank.',
            isNatural: false,
            feedback: 'At an airport, “boarding” means entering the aircraft.',
          ),
          ConversationReply(
            text: 'Gate twelve B?',
            isNatural: false,
            feedback: 'Polite confirmation: “Gate B12 at 4:30, correct?”',
          ),
        ],
      ),
    ],
  ),
];
