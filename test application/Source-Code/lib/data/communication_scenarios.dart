class DialogueTurn {
  const DialogueTurn({
    required this.speaker,
    required this.line,
    this.note,
  });

  final String speaker;
  final String line;
  final String? note;
}

class ConversationOption {
  const ConversationOption({
    required this.reply,
    required this.isBest,
    required this.feedback,
  });

  final String reply;
  final bool isBest;
  final String feedback;
}

class CommunicationScenario {
  const CommunicationScenario({
    required this.id,
    required this.title,
    required this.setting,
    required this.level,
    required this.goal,
    required this.keyWords,
    required this.dialogue,
    required this.promptQuestion,
    required this.options,
  });

  final String id;
  final String title;
  final String setting;
  final String level;
  final String goal;
  final List<String> keyWords;
  final List<DialogueTurn> dialogue;
  final String promptQuestion;
  final List<ConversationOption> options;
}

const communicationScenarios = [
  CommunicationScenario(
    id: 'greeting_small_talk',
    title: 'Greeting & Small Talk',
    setting: 'Everyday',
    level: 'Beginner',
    goal: 'Start a friendly conversation and keep it flowing naturally.',
    keyWords: ['rapport', 'courteous', 'commute', 'routine'],
    dialogue: [
      DialogueTurn(
        speaker: 'Maya',
        line: 'Good morning! How was your commute today?',
        note: 'Simple open question to start a warm chat.',
      ),
      DialogueTurn(
        speaker: 'Alex',
        line: 'Pretty smooth, thanks! The train was right on time. How about you?',
        note: 'Answer briefly and return the question.',
      ),
      DialogueTurn(
        speaker: 'Maya',
        line: 'I walked in early to grab a coffee before starting my routine.',
      ),
    ],
    promptQuestion:
        'Your neighbour asks, "Have you settled into the neighbourhood yet?" What is the most natural reply?',
    options: [
      ConversationOption(
        reply:
            'Yes, mostly! Everyone has been so welcoming, and I found a great café nearby.',
        isBest: true,
        feedback:
            'Warm, polite, and gives a detail that invites the conversation to continue.',
      ),
      ConversationOption(
        reply: 'Yes. Okay.',
        isBest: false,
        feedback:
            'Too abrupt—adding a friendly detail keeps small talk natural.',
      ),
      ConversationOption(
        reply: 'Why do you ask me that?',
        isBest: false,
        feedback:
            'Sounds defensive in casual conversation when someone is being friendly.',
      ),
    ],
  ),
  CommunicationScenario(
    id: 'job_interview',
    title: 'Job Interview Introduction',
    setting: 'Career',
    level: 'Intermediate',
    goal: 'Speak with clarity and confidence when introducing your strengths.',
    keyWords: ['articulate', 'proactive', 'collaborate', 'expertise'],
    dialogue: [
      DialogueTurn(
        speaker: 'Interviewer',
        line: 'Thanks for joining us. Could you tell me how you handle tight deadlines?',
      ),
      DialogueTurn(
        speaker: 'Candidate',
        line: 'Certainly. I stay proactive by breaking tasks into clear milestones and communicating early with teammates.',
        note: 'Specific, structured, and positive.',
      ),
      DialogueTurn(
        speaker: 'Interviewer',
        line: 'That sounds practical. What part of teamwork do you enjoy most?',
      ),
    ],
    promptQuestion:
        'The interviewer asks, "What would you say is your biggest strength?" Which response works best?',
    options: [
      ConversationOption(
        reply: 'I just do whatever my manager tells me without asking questions.',
        isBest: false,
        feedback:
            'Sounds passive; employers appreciate initiative and clear communication.',
      ),
      ConversationOption(
        reply:
            'I collaborate well across teams and stay calm under pressure to deliver concise, reliable results.',
        isBest: true,
        feedback:
            'Clear, confident, and directly highlights workplace strengths.',
      ),
      ConversationOption(
        reply: 'I have no weaknesses and I am better than everyone else.',
        isBest: false,
        feedback:
            'Overconfident and unhelpful—keep answers grounded and specific.',
      ),
    ],
  ),
  CommunicationScenario(
    id: 'team_standup',
    title: 'Workplace Team Check-In',
    setting: 'Professional',
    level: 'Intermediate',
    goal: 'Give a concise progress update and ask for clarification politely.',
    keyWords: ['concise', 'clarify', 'deadline', 'feedback'],
    dialogue: [
      DialogueTurn(
        speaker: 'Sam',
        line: 'Morning team! Quick update: the client presentation is nearly ready, and I would love feedback on slide four.',
      ),
      DialogueTurn(
        speaker: 'Priya',
        line: 'Sure! Could you clarify whether the budget chart includes next quarter’s forecast?',
        note: 'Polite phrasing using "Could you clarify..."',
      ),
      DialogueTurn(
        speaker: 'Sam',
        line: 'Good catch—I will add that before our afternoon deadline.',
      ),
    ],
    promptQuestion:
        'You are stuck on a task and need help from a colleague. How should you ask?',
    options: [
      ConversationOption(
        reply: 'Fix this part for me right now, I do not get it.',
        isBest: false,
        feedback:
            'Too demanding—state what you tried and ask politely for a brief look.',
      ),
      ConversationOption(
        reply:
            'Hi Jordan, when you have five minutes, could you help me clarify the format for this deliverable?',
        isBest: true,
        feedback:
            'Respectful of their time, specific, and collaborative.',
      ),
      ConversationOption(
        reply: 'Nothing works and I will just skip it today.',
        isBest: false,
        feedback:
            'Avoids communicating blockers early to the team.',
      ),
    ],
  ),
  CommunicationScenario(
    id: 'cafe_order',
    title: 'Ordering at a Café',
    setting: 'Daily Life',
    level: 'Beginner',
    goal: 'Make polite requests and check ingredients clearly.',
    keyWords: ['courteous', 'convenient', 'leisure', 'clarify'],
    dialogue: [
      DialogueTurn(
        speaker: 'Barista',
        line: 'Hi there! What can I get started for you today?',
      ),
      DialogueTurn(
        speaker: 'Customer',
        line: 'Hi! Could I please have a medium iced latte with oat milk?',
        note: '"Could I please have..." sounds polite and natural.',
      ),
      DialogueTurn(
        speaker: 'Barista',
        line: 'Of course! Anything to eat with that?',
      ),
    ],
    promptQuestion:
        'You want to check if a pastry contains nuts. What is the clearest, most polite way to ask?',
    options: [
      ConversationOption(
        reply: 'Excuse me, could you let me know if that almond croissant has peanuts too?',
        isBest: true,
        feedback:
            'Polite, clear, and easy for the staff member to answer accurately.',
      ),
      ConversationOption(
        reply: 'Tell me everything inside that cake immediately.',
        isBest: false,
        feedback: 'Sounds overly harsh for an everyday café interaction.',
      ),
      ConversationOption(
        reply: 'Maybe I want that, maybe not.',
        isBest: false,
        feedback: 'Does not clearly ask the question you need answered.',
      ),
    ],
  ),
  CommunicationScenario(
    id: 'travel_directions',
    title: 'Asking for Directions',
    setting: 'Travel',
    level: 'Beginner',
    goal: 'Ask for and confirm directions when exploring a new place.',
    keyWords: ['navigate', 'landmark', 'itinerary', 'destination'],
    dialogue: [
      DialogueTurn(
        speaker: 'Traveler',
        line: 'Excuse me, could you point me toward the central museum?',
      ),
      DialogueTurn(
        speaker: 'Local',
        line: 'Walk straight down this street for two blocks, then turn left at the clock tower landmark.',
      ),
      DialogueTurn(
        speaker: 'Traveler',
        line: 'Got it—two blocks straight and left at the clock tower. Thank you so much!',
        note: 'Repeating key steps confirms you understood correctly.',
      ),
    ],
    promptQuestion:
        'Someone gave directions quickly and you missed the last turn. What should you say?',
    options: [
      ConversationOption(
        reply: 'You spoke way too fast, say it again.',
        isBest: false,
        feedback: 'Can sound rude; polite phrasing gets better help.',
      ),
      ConversationOption(
        reply:
            'Thank you! Just to make sure I navigate correctly, did you say left or right after the bridge?',
        isBest: true,
        feedback:
            'Appreciative, calm, and confirms the exact step you need.',
      ),
      ConversationOption(
        reply: 'Never mind, I will just walk randomly.',
        isBest: false,
        feedback: 'Ends the conversation without getting the information you needed.',
      ),
    ],
  ),
  CommunicationScenario(
    id: 'support_call',
    title: 'Resolving an Issue Calmly',
    setting: 'Customer Service',
    level: 'Advanced',
    goal: 'Explain a problem diplomatically and agree on a clear next step.',
    keyWords: ['diplomatic', 'empathy', 'accountable', 'relief'],
    dialogue: [
      DialogueTurn(
        speaker: 'Agent',
        line: 'Thank you for calling support. How can I help you today?',
      ),
      DialogueTurn(
        speaker: 'Caller',
        line: 'Hi! My order arrived with a missing item, and I would appreciate help sorting it out.',
        note: 'State the issue clearly without raising tone.',
      ),
      DialogueTurn(
        speaker: 'Agent',
        line: 'I completely understand—let me verify your order number and send a replacement right away.',
      ),
    ],
    promptQuestion:
        'The support agent confirms a refund will take 3 business days. How do you close politely?',
    options: [
      ConversationOption(
        reply:
            'Thanks for resolving that so quickly. Could you email me the confirmation reference for my records?',
        isBest: true,
        feedback:
            'Courteous, appreciative, and ensures you have written confirmation.',
      ),
      ConversationOption(
        reply: 'Whatever, hurry up.',
        isBest: false,
        feedback: 'Dismissive and skips confirming the reference number.',
      ),
      ConversationOption(
        reply: 'I do not believe you.',
        isBest: false,
        feedback: 'Escalates tension instead of asking for confirmation details.',
      ),
    ],
  ),
];
