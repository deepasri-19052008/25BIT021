class InterviewQuestion {
  const InterviewQuestion({
    required this.id,
    required this.category,
    required this.question,
    required this.whyAsked,
    required this.modelAnswer,
    required this.situation,
    required this.task,
    required this.action,
    required this.result,
    required this.keyPhrases,
    required this.tip,
    this.followUp,
  });

  final String id;
  final String category;
  final String question;
  final String whyAsked;
  final String modelAnswer;
  final String situation;
  final String task;
  final String action;
  final String result;
  final List<String> keyPhrases;
  final String tip;
  final String? followUp;
}

const interviewCategories = [
  'All',
  'Introduction',
  'Behavioral',
  'Strengths',
  'Teamwork',
  'Problem Solving',
  'Closing',
];

const interviewQuestions = [
  InterviewQuestion(
    id: 'tell_me_about_yourself',
    category: 'Introduction',
    question: 'Tell me about yourself.',
    whyAsked:
        'Interviewers want a concise, confident summary that connects your background to this role.',
    modelAnswer:
        'I am a motivated professional with hands-on experience in collaborative projects and clear communication. I enjoy breaking complex problems into practical milestones, and I am excited to bring that proactive approach to your team.',
    situation:
        'Open with your present role or most relevant experience rather than your entire life story.',
    task: 'Connect your strengths to what the role actually needs.',
    action:
        'Give one specific example of your impact, then mention what you are looking for next.',
    result: 'End with a genuine reason why this company and role interest you.',
    keyPhrases: ['proactive', 'collaborate', 'milestone', 'expertise'],
    tip: 'Keep it to 60–90 seconds and practise the ending so it sounds natural.',
    followUp: 'What drew you specifically to our team?',
  ),
  InterviewQuestion(
    id: 'why_this_role',
    category: 'Introduction',
    question: 'Why are you interested in this position?',
    whyAsked:
        'They are checking that you understand the role and made a thoughtful choice.',
    modelAnswer:
        'I am drawn to the mix of ownership and collaboration this role offers. The emphasis on clear deliverables and measurable impact matches the way I like to work, and I am eager to contribute my analytical and communication skills.',
    situation: 'Research the team, product, or mission before the interview.',
    task: 'Identify two genuine overlaps between your strengths and the role.',
    action: 'Explain one overlap with a concrete example from past work.',
    result: 'Close with what you hope to learn and achieve in the first months.',
    keyPhrases: ['deliverable', 'analytical', 'accountable', 'initiative'],
    tip: 'Avoid generic praise; mention a specific detail from the job description.',
    followUp: 'What would you want to accomplish in your first 90 days?',
  ),
  InterviewQuestion(
    id: 'biggest_strength',
    category: 'Strengths',
    question: 'What would you say is your greatest strength?',
    whyAsked:
        'This tests self-awareness and whether your strength maps to the job.',
    modelAnswer:
        'I would say my greatest strength is staying composed and structured under tight deadlines. I communicate early, break work into clear milestones, and make sure stakeholders know what to expect, which keeps the whole team aligned.',
    situation: 'Pick a strength that appears repeatedly in the job description.',
    task: 'Prove it instead of just naming it.',
    action: 'Describe the specific habit or method you use.',
    result: 'Share the outcome for your team or project.',
    keyPhrases: ['composed', 'stakeholder', 'concise', 'deadline'],
    tip: 'One strength with a crisp example beats a list of three vague adjectives.',
    followUp: 'Can you give me an example of when you used that strength?',
  ),
  InterviewQuestion(
    id: 'areas_to_improve',
    category: 'Strengths',
    question: 'What is an area you are working to improve?',
    whyAsked:
        'They look for honesty, self-reflection, and a real plan for growth.',
    modelAnswer:
        'Earlier, I sometimes took on too much before delegating. I have started using a weekly priority review and clear check-ins, which helped me distribute work more confidently and still meet every deadline. It is a habit I keep refining.',
    situation: 'Choose a genuine, non-critical habit rather than a fake weakness.',
    task: 'Show you noticed its impact on your work.',
    action: 'Explain the concrete system or practice you adopted.',
    result: 'Mention the measurable improvement and that you are still growing.',
    keyPhrases: ['delegate', 'prioritize', 'reflect', 'consistent'],
    tip: 'Never say "I have no weaknesses" — it signals a lack of reflection.',
    followUp: 'How do you measure whether that change is working?',
  ),
  InterviewQuestion(
    id: 'tight_deadline',
    category: 'Behavioral',
    question: 'Tell me about a time you handled a tight deadline.',
    whyAsked:
        'A classic behavioural question about planning, prioritisation, and composure.',
    modelAnswer:
        'In my previous project, a key deliverable moved up by a week. I mapped the remaining tasks, clarified the must-have scope with our stakeholder, and shared a concise daily update with the team. We delivered the core version on time with zero surprises.',
    situation: 'Set the scene: project, deadline change, and pressure.',
    task: 'Explain your specific responsibility.',
    action: 'Walk through the steps you took in order.',
    result: 'Quantify the outcome and what you learned.',
    keyPhrases: ['deadline', 'clarify', 'milestone', 'deliverable'],
    tip: 'Use the STAR structure: Situation, Task, Action, Result.',
    followUp: 'What would you do differently if it happened again?',
  ),
  InterviewQuestion(
    id: 'handled_conflict',
    category: 'Teamwork',
    question: 'Describe a time you resolved a disagreement with a colleague.',
    whyAsked:
        'They want to see empathy, active listening, and diplomatic communication.',
    modelAnswer:
        'A teammate and I disagreed on the direction of a proposal. I asked to understand their reasoning first, then we compared both options against our shared goal and agreed on a hybrid approach. The conversation strengthened our rapport and the final result was better.',
    situation: 'Describe the disagreement without blaming anyone.',
    task: 'State the shared goal you both cared about.',
    action: 'Show how you listened, clarified, and found common ground.',
    result: 'Explain the positive outcome and stronger working relationship.',
    keyPhrases: ['empathy', 'diplomatic', 'rapport', 'clarify'],
    tip: 'Focus on the process and the shared objective, not on who was "right".',
    followUp: 'How do you give feedback when tensions are high?',
  ),
  InterviewQuestion(
    id: 'led_a_project',
    category: 'Teamwork',
    question: 'Tell me about a time you led a team or initiative.',
    whyAsked:
        'Assesses initiative, accountability, and the ability to bring others along.',
    modelAnswer:
        'I coordinated a cross-functional launch with four colleagues. I created a shared timeline, delegated clear ownership, and held brief weekly check-ins to surface blockers early. We shipped ahead of schedule and everyone knew exactly what they owned.',
    situation: 'Explain the group, goal, and your role.',
    task: 'Describe what needed coordination.',
    action: 'Highlight how you communicated, delegated, and unblocked the team.',
    result: 'Share the result and the team’s feedback.',
    keyPhrases: ['initiative', 'delegate', 'accountable', 'collaborate'],
    tip: 'Good leadership in an answer often sounds like clarity and service.',
    followUp: 'How did you handle someone who missed a milestone?',
  ),
  InterviewQuestion(
    id: 'solved_complex_problem',
    category: 'Problem Solving',
    question: 'Walk me through a complex problem you solved.',
    whyAsked:
        'They are testing structured thinking, not just the final answer.',
    modelAnswer:
        'Our reporting process was producing inconsistent numbers. I traced the issue to two data sources, documented a clean validation step, and automated the check. That reduced manual reviews by half and made the reports reliable for every stakeholder.',
    situation: 'Describe the symptom and why it mattered.',
    task: 'State what you needed to diagnose and fix.',
    action: 'Break down your investigation and decision in logical steps.',
    result: 'Give a concrete before-and-after outcome.',
    keyPhrases: ['analyze', 'diagnose', 'automation', 'reliable'],
    tip: 'Narrate your thinking aloud as if the interviewer is beside you.',
    followUp: 'What trade-offs did you consider?',
  ),
  InterviewQuestion(
    id: 'received_feedback',
    category: 'Problem Solving',
    question: 'Tell me about constructive feedback you received and acted on.',
    whyAsked:
        'Shows coachability, humility, and the ability to turn criticism into results.',
    modelAnswer:
        'My manager noted that my updates were too detailed for senior stakeholders. I restructured them into a short headline, two decisions, and any risks. Within a month, meetings were shorter and stakeholders said the updates were much easier to act on.',
    situation: 'Give the context of the feedback without defensiveness.',
    task: 'Explain what needed to change.',
    action: 'Show the exact adjustment you made.',
    result: 'Describe the improvement in outcomes or feedback.',
    keyPhrases: ['feedback', 'concise', 'resilient', 'adapt'],
    tip: 'Acknowledge the feedback first, before jumping to your justification.',
    followUp: 'How do you ask for feedback proactively now?',
  ),
  InterviewQuestion(
    id: 'unclear_requirements',
    category: 'Problem Solving',
    question: 'What do you do when a project brief is unclear?',
    whyAsked:
        'Tests whether you ask clarifying questions before wasting effort.',
    modelAnswer:
        'I first summarise my understanding in writing and ask targeted questions about scope, priority, and success criteria. Then I confirm a small first milestone so we can validate direction early and adjust before investing too much time.',
    situation: 'Explain why ambiguity is risky on a project.',
    task: 'Show your goal: shared clarity without slowing the team down.',
    action: 'Describe your clarifying questions and written summary.',
    result: 'Explain how early alignment saved rework.',
    keyPhrases: ['clarify', 'scope', 'pragmatic', 'alignment'],
    tip: 'Structured questions signal seniority more than guessing does.',
    followUp: 'How do you handle a stakeholder who cannot answer right away?',
  ),
  InterviewQuestion(
    id: 'questions_for_us',
    category: 'Closing',
    question: 'What questions do you have for us?',
    whyAsked:
        'Strong questions show genuine interest and help you evaluate the role.',
    modelAnswer:
        'I would love to know what success looks like in the first six months for this role, and how the team usually shares feedback and celebrates wins. I am also curious about the biggest priority the team is tackling this quarter.',
    situation: 'Prepare two or three thoughtful questions in advance.',
    task: 'Show that you are evaluating fit, not just hoping to be hired.',
    action: 'Ask about success measures, team habits, and priorities.',
    result: 'Use their answers to decide if the environment suits you.',
    keyPhrases: ['insightful', 'priorities', 'collaborate', 'feedback'],
    tip: 'Avoid asking about salary or perks in this slot — save those for later stages.',
  ),
  InterviewQuestion(
    id: 'why_hire_you',
    category: 'Closing',
    question: 'Why should we hire you?',
    whyAsked:
        'Your final chance to connect your value directly to their needs.',
    modelAnswer:
        'You should hire me because I combine reliable execution with clear, empathetic communication. I take ownership of deliverables, clarify ambiguity early, and help teams stay calm and aligned when deadlines get tight — and I am eager to bring that to this role.',
    situation: 'Recall the two or three requirements that matter most.',
    task: 'Match each one to a strength you can prove.',
    action: 'Deliver a confident, concise summary without repeating your résumé.',
    result: 'End with enthusiasm and an open invitation to discuss further.',
    keyPhrases: ['accountable', 'articulate', 'reliable', 'proactive'],
    tip: 'Practise this answer out loud until it takes under 45 seconds.',
  ),
];

class SpeakingPrompt {
  const SpeakingPrompt({
    required this.id,
    required this.category,
    required this.title,
    required this.text,
    required this.tip,
    this.keyWords = const [],
  });

  final String id;
  final String category;
  final String title;
  final String text;
  final String tip;
  final List<String> keyWords;
}

const speakingCategories = [
  'All',
  'Everyday',
  'Interview',
  'Pronunciation',
  'Fluency',
];

const speakingPrompts = [
  SpeakingPrompt(
    id: 'sp_intro',
    category: 'Everyday',
    title: 'Introduce yourself',
    text: 'Hi, I am happy to meet you. I enjoy learning new words and using them in real conversations every day.',
    tip: 'Pause briefly after "meet you" and keep your tone warm and relaxed.',
    keyWords: ['conversation', 'genuine', 'courteous'],
  ),
  SpeakingPrompt(
    id: 'sp_cafe',
    category: 'Everyday',
    title: 'Order politely',
    text: 'Excuse me, could I please have a medium coffee with oat milk, and could you let me know if the pastry contains nuts?',
    tip: 'Stress "could I please" and "could you let me know" for polite intonation.',
    keyWords: ['courteous', 'clarify', 'convenient'],
  ),
  SpeakingPrompt(
    id: 'sp_opinion',
    category: 'Everyday',
    title: 'Share an opinion clearly',
    text: 'In my view, clear communication matters more than using complicated words, because it helps everyone stay on the same page.',
    tip: 'Use "In my view" to signal an opinion, then give one concrete reason.',
    keyWords: ['articulate', 'concise', 'persuasive'],
  ),
  SpeakingPrompt(
    id: 'sp_interview_strength',
    category: 'Interview',
    title: 'Describe a strength',
    text: 'I stay proactive under tight deadlines by breaking work into clear milestones and communicating early with my teammates.',
    tip: 'Speak at a steady pace and land clearly on "milestones" and "communicating".',
    keyWords: ['proactive', 'deadline', 'milestone', 'collaborate'],
  ),
  SpeakingPrompt(
    id: 'sp_interview_question',
    category: 'Interview',
    title: 'Ask about success',
    text: 'What would success look like in this role during the first six months, and how does the team usually share feedback?',
    tip: 'Keep your intonation rising gently on the first question and falling on the second.',
    keyWords: ['feedback', 'insightful', 'deliverable'],
  ),
  SpeakingPrompt(
    id: 'sp_twister_1',
    category: 'Pronunciation',
    title: 'Clear consonant practice',
    text: 'She sells seashells by the seashore, and the shells she sells are surely seashells.',
    tip: 'Slow down first, then increase speed while keeping the "s" and "sh" sounds distinct.',
    keyWords: ['articulate', 'clarity'],
  ),
  SpeakingPrompt(
    id: 'sp_twister_2',
    category: 'Pronunciation',
    title: 'Rhythm & stress',
    text: 'Whether the weather is fine or whether the weather is not, we will weather the weather whatever the weather.',
    tip: 'Group words in small phrases and stress the content words, not every syllable.',
    keyWords: ['resilient', 'composed'],
  ),
  SpeakingPrompt(
    id: 'sp_fluency',
    category: 'Fluency',
    title: '30-second topic ramp',
    text: 'One habit that has helped me grow is reviewing three new words each evening, writing a short sentence with each one, and saying them out loud before bed.',
    tip: 'Try saying it once slowly for accuracy and once at a natural conversational pace.',
    keyWords: ['habit', 'routine', 'consistent'],
  ),
];
