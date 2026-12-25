import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Anonymous, on-device mental wellness reading library.
enum ResourceCategory {
  stress,
  examAnxiety,
  relationships,
  selfCare;

  String get label {
    switch (this) {
      case ResourceCategory.stress:
        return 'Stress';
      case ResourceCategory.examAnxiety:
        return 'Exam anxiety';
      case ResourceCategory.relationships:
        return 'Relationships';
      case ResourceCategory.selfCare:
        return 'Self-care';
    }
  }

  String get tagline {
    switch (this) {
      case ResourceCategory.stress:
        return 'Slow down and find steady ground';
      case ResourceCategory.examAnxiety:
        return 'Calm your mind before and during exams';
      case ResourceCategory.relationships:
        return 'Connect with kindness and clear limits';
      case ResourceCategory.selfCare:
        return 'Gentle habits that restore your energy';
    }
  }

  IconData get icon {
    switch (this) {
      case ResourceCategory.stress:
        return Icons.air_rounded;
      case ResourceCategory.examAnxiety:
        return Icons.menu_book_rounded;
      case ResourceCategory.relationships:
        return Icons.favorite_rounded;
      case ResourceCategory.selfCare:
        return Icons.spa_rounded;
    }
  }

  Color get color {
    switch (this) {
      case ResourceCategory.stress:
        return AppColors.mintDeep;
      case ResourceCategory.examAnxiety:
        return AppColors.blueAccent;
      case ResourceCategory.relationships:
        return AppColors.lavenderDeep;
      case ResourceCategory.selfCare:
        return AppColors.mintDeep;
    }
  }

  Color get soft {
    switch (this) {
      case ResourceCategory.stress:
        return AppColors.mintSoft;
      case ResourceCategory.examAnxiety:
        return AppColors.blueSoft;
      case ResourceCategory.relationships:
        return AppColors.lavenderSoft;
      case ResourceCategory.selfCare:
        return AppColors.lavenderSoft;
    }
  }
}

class ResourceSection {
  const ResourceSection({required this.heading, required this.body});

  final String heading;
  final String body;
}

class WellnessArticle {
  const WellnessArticle({
    required this.id,
    required this.category,
    required this.title,
    required this.summary,
    required this.readMinutes,
    required this.sections,
    required this.tryThis,
  });

  final String id;
  final ResourceCategory category;
  final String title;
  final String summary;
  final int readMinutes;
  final List<ResourceSection> sections;
  final List<String> tryThis;
}

/// Curated campus-friendly articles. No account, tracking, or personal data.
const List<WellnessArticle> wellnessArticles = [
  WellnessArticle(
    id: 'grounding-when-overwhelmed',
    category: ResourceCategory.stress,
    title: 'Grounding when everything feels like too much',
    summary: 'A short, private reset for noisy days when deadlines and messages pile up.',
    readMinutes: 4,
    sections: [
      ResourceSection(
        heading: 'Notice without fighting it',
        body: 'Stress is your body preparing to protect you. Instead of telling yourself to stop feeling it, try naming what is happening: "My shoulders are tight and my mind is racing." Naming a feeling often makes it a little smaller and gives you room to choose what comes next.',
      ),
      ResourceSection(
        heading: 'Come back to the room',
        body: 'Look around and quietly name five things you can see, four you can feel, three you can hear, two you can smell, and one you can taste. This gentle 5-4-3-2-1 exercise lets your attention rest on something steady right in front of you.',
      ),
      ResourceSection(
        heading: 'Pick one small next step',
        body: 'When everything feels urgent, a whole to-do list can freeze you. Choose just one task that takes under five minutes — opening a document, sending one message, or drinking a glass of water. Small movement counts.',
      ),
    ],
    tryThis: [
      'Unclench your jaw and drop your shoulders for one slow breath.',
      'Try the 5-4-3-2-1 senses check wherever you are.',
      'Write down one tiny next step instead of the whole list.',
    ],
  ),
  WellnessArticle(
    id: 'calmer-busy-week',
    category: ResourceCategory.stress,
    title: 'A calmer way to plan a busy week',
    summary: 'How to make room for rest without falling behind on classes and assignments.',
    readMinutes: 5,
    sections: [
      ResourceSection(
        heading: 'Start with the fixed points',
        body: 'Put lectures, deadlines, and sleep on your calendar first. Seeing the real shape of the week helps you make kinder promises to yourself instead of overfilling every free hour.',
      ),
      ResourceSection(
        heading: 'Leave breathing room',
        body: 'A plan with no empty space is a plan that breaks the moment something unexpected happens. Leave short gaps between commitments for travel, meals, and a five-minute pause. White space is part of the plan, not wasted time.',
      ),
      ResourceSection(
        heading: 'Lower the bar on rough days',
        body: 'On days when you have less energy, ask what would be "good enough" rather than perfect. A short reading or a rough draft keeps momentum without turning rest into a reward you have to earn.',
      ),
    ],
    tryThis: [
      'List your three fixed commitments for tomorrow before adding anything else.',
      'Block one 20-minute rest slot as if it were a class.',
      'Choose one task that can be "good enough" this week.',
    ],
  ),
  WellnessArticle(
    id: 'before-the-exam',
    category: ResourceCategory.examAnxiety,
    title: 'Before the exam: settling your nervous system',
    summary: 'Simple ways to steady your body and thoughts in the hours leading up to a test.',
    readMinutes: 4,
    sections: [
      ResourceSection(
        heading: 'A racing heart is not a failure',
        body: 'Feeling alert before an exam is normal. Your body is mobilising energy. You do not need to feel completely calm to do well — you only need enough steadiness to begin.',
      ),
      ResourceSection(
        heading: 'Swap endless re-reading for active recall',
        body: 'Closing your notes and writing down what you remember is more reassuring than scrolling through pages again. Even five minutes of recall shows you what you actually know and gives your mind a clear place to start.',
      ),
      ResourceSection(
        heading: 'Protect the basics',
        body: 'Water, a real meal, and sleep do more for focus than an extra late-night cram. Pack what you need the night before so the morning holds fewer decisions.',
      ),
    ],
    tryThis: [
      'Breathe in for 4 counts, out for 6 counts, three times.',
      'Write three key ideas from memory without looking at notes.',
      'Set out your pen, ID, and water the night before.',
    ],
  ),
  WellnessArticle(
    id: 'during-the-exam',
    category: ResourceCategory.examAnxiety,
    title: 'During the exam: resetting after a hard question',
    summary: 'What to do when your mind goes blank halfway through a paper.',
    readMinutes: 3,
    sections: [
      ResourceSection(
        heading: 'Pause, then move',
        body: 'A blank mind is usually a stress response, not a sign that you have forgotten everything. Put your pen down for two slow breaths, then move to an easier question. Returning later often brings the answer back with less pressure.',
      ),
      ResourceSection(
        heading: 'Write something small',
        body: 'If you cannot see the full answer, write one definition, one formula, or one sentence you are sure of. Starting small can unlock the rest without demanding perfection all at once.',
      ),
      ResourceSection(
        heading: 'Keep perspective in the room',
        body: 'One difficult question is one small part of the paper. Remind yourself quietly: "I only need to take the next step." Trust the preparation you have already done.',
      ),
    ],
    tryThis: [
      'Two slow out-breaths before turning the page.',
      'Skip and mark a hard question, then answer one you know.',
      'Jot down a single relevant fact to get moving again.',
    ],
  ),
  WellnessArticle(
    id: 'gentle-boundaries',
    category: ResourceCategory.relationships,
    title: 'Setting gentle boundaries with friends',
    summary:
        'Saying no clearly while keeping the warmth in your relationships.',
    readMinutes: 5,
    sections: [
      ResourceSection(
        heading: 'A boundary is not a rejection',
        body: 'Limits tell people how to care for you; they do not push people away. Being clear about what you can offer — a short call rather than a late-night chat, for example — is often kinder than agreeing and quietly feeling resentful.',
      ),
      ResourceSection(
        heading: 'Keep it short and honest',
        body: 'You do not need a long explanation. "I care about you, and I do not have energy to talk tonight. Can we catch up on Saturday?" is warm, clear, and easy to understand.',
      ),
      ResourceSection(
        heading: 'Expect a little awkwardness',
        body: 'The first time you set a limit it may feel uncomfortable, especially if you are used to saying yes. Discomfort does not mean you did something wrong. Give the other person time to adjust.',
      ),
    ],
    tryThis: [
      'Prepare one short sentence you can reuse: "I cannot tonight, but..."',
      'Name what you can offer instead of only what you cannot.',
      'Check in with yourself after: did the limit feel respectful?',
    ],
  ),
  WellnessArticle(
    id: 'hard-conversations',
    category: ResourceCategory.relationships,
    title: 'When a conversation feels hard',
    summary: 'A calmer way to raise a concern with a roommate, classmate, or partner.',
    readMinutes: 4,
    sections: [
      ResourceSection(
        heading: 'Choose a quiet moment',
        body: 'Timing matters. Bringing up a sensitive topic when someone is rushing to class or already stressed often raises defensiveness. Ask if it is a good time, or suggest a calm moment later.',
      ),
      ResourceSection(
        heading: 'Describe the impact, not the person',
        body: 'Starting with "I" keeps the conversation about your experience rather than their character. "I get distracted when the lights stay on late" is easier to hear than "You never consider anyone."',
      ),
      ResourceSection(
        heading: 'Listen for what they need too',
        body: 'Aim for understanding before solving. If the conversation gets heated, it is okay to pause and return to it when both of you are calmer.',
      ),
    ],
    tryThis: [
      'Ask: "Is now a good time to talk about something small?"',
      'Use one "I feel / I need" sentence before making a request.',
      'Agree to pause if voices start to rise.',
    ],
  ),
  WellnessArticle(
    id: 'small-habits',
    category: ResourceCategory.selfCare,
    title: 'Small daily habits that actually stick',
    summary:
        'Build a gentle routine without turning self-care into another task.',
    readMinutes: 4,
    sections: [
      ResourceSection(
        heading: 'Make it almost too small to fail',
        body: 'Two minutes of stretching, one glass of water in the morning, or a short walk between classes is easier to repeat than an hour-long routine. Consistency grows from small, kind promises.',
      ),
      ResourceSection(
        heading: 'Attach it to something you already do',
        body: 'Link a new habit to an existing moment: after brushing your teeth, take three slow breaths; after lunch, step outside for five minutes. Familiar cues need less willpower.',
      ),
      ResourceSection(
        heading: 'Let missed days be normal',
        body: 'Skipping a day does not erase your progress. The habit that lasts is the one you can return to without guilt or an all-or-nothing rule.',
      ),
    ],
    tryThis: [
      'Choose one two-minute habit and one existing cue for it today.',
      'Keep the bar low enough to do even on a tired day.',
      'Return gently after a missed day instead of starting over.',
    ],
  ),
  WellnessArticle(
    id: 'rest-without-guilt',
    category: ResourceCategory.selfCare,
    title: 'Rest without guilt',
    summary: 'Why pausing is part of learning and how to let yourself truly switch off.',
    readMinutes: 3,
    sections: [
      ResourceSection(
        heading: 'Rest is not a reward',
        body: 'Your brain consolidates what you study while you rest. Taking a break is not proof of laziness; it is part of how you recover and keep going steadily.',
      ),
      ResourceSection(
        heading: 'Give your mind a clear stopping point',
        body: 'Write down where you stopped and what you will do next. This small note tells your mind it is safe to step away instead of replaying the task all evening.',
      ),
      ResourceSection(
        heading: 'Choose rest that actually restores',
        body: 'Scrolling can look like a break while leaving you more drained. Try something that lowers the volume: a short walk, music, a shower, a quiet room, or a few minutes of guided breathing.',
      ),
    ],
    tryThis: [
      'Write one line about your next step before closing your notes.',
      'Take a 10-minute screen-free reset.',
      'Remind yourself: rest helps you learn, it does not undo it.',
    ],
  ),
];

WellnessArticle? articleById(String id) {
  for (final article in wellnessArticles) {
    if (article.id == id) return article;
  }
  return null;
}
