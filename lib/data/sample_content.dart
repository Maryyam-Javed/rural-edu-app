import '../models.dart';

/// Two subjects with hand-authored lesson packs, matching the PRD's
/// "hand-authored Markdown lesson packs is enough to demonstrate the
/// offline/sync mechanics" scope note (section 10).
final List<LessonPack> availableLessonPacks = [
  LessonPack(
    id: 'pack_math_fractions',
    subject: 'Mathematics',
    title: 'Grade 6 Math: Fractions Basics',
    version: 1,
    sizeMB: 4.2,
    lessons: [
      Lesson(
        id: 'lesson_frac_1',
        packId: 'pack_math_fractions',
        title: 'What is a Fraction?',
        order: 1,
        contentMarkdown: '''
# What is a Fraction?

A fraction shows a part of a whole. It is written as two numbers separated by a line:

- The **numerator** (top number) shows how many parts we have.
- The **denominator** (bottom number) shows how many equal parts the whole is divided into.

## Example
If a chapati is cut into 4 equal pieces and you eat 1 piece, you ate 1/4 of the chapati.

- Numerator = 1
- Denominator = 4

## Try it yourself
Look around your home. Find something you can divide into equal parts — an orange, a roti, a piece of paper — and think about what fraction one part represents.
''',
        quiz: Quiz(id: 'quiz_frac_1', questions: [
          Question(
            id: 'q1',
            type: QuestionType.mcq,
            text: 'In the fraction 3/5, what is the numerator?',
            options: ['3', '5', '8', '2'],
            correctAnswer: '3',
          ),
          Question(
            id: 'q2',
            type: QuestionType.trueFalse,
            text: 'The denominator tells us how many equal parts the whole is divided into.',
            options: ['True', 'False'],
            correctAnswer: 'True',
          ),
          Question(
            id: 'q3',
            type: QuestionType.fillBlank,
            text: 'If you cut a roti into 4 equal pieces and eat 1, you ate ___ of the roti (as a fraction, e.g. 1/4).',
            options: [],
            correctAnswer: '1/4',
          ),
        ]),
      ),
      Lesson(
        id: 'lesson_frac_2',
        packId: 'pack_math_fractions',
        title: 'Comparing Fractions',
        order: 2,
        contentMarkdown: '''
# Comparing Fractions

When two fractions have the **same denominator**, the one with the bigger numerator is larger.

## Example
3/5 is bigger than 2/5, because 3 is bigger than 2, and both are divided into 5 equal parts.

## Different denominators
When denominators are different, it helps to imagine the same whole (like a chapati) cut into different numbers of pieces, then compare the size of one piece.
''',
        quiz: Quiz(id: 'quiz_frac_2', questions: [
          Question(
            id: 'q1',
            type: QuestionType.mcq,
            text: 'Which fraction is larger: 4/7 or 2/7?',
            options: ['4/7', '2/7', 'They are equal', 'Cannot tell'],
            correctAnswer: '4/7',
          ),
          Question(
            id: 'q2',
            type: QuestionType.trueFalse,
            text: '1/2 is larger than 1/4.',
            options: ['True', 'False'],
            correctAnswer: 'True',
          ),
        ]),
      ),
      Lesson(
        id: 'lesson_frac_3',
        packId: 'pack_math_fractions',
        title: 'Adding Fractions (Same Denominator)',
        order: 3,
        contentMarkdown: '''
# Adding Fractions (Same Denominator)

When denominators match, just add the numerators and keep the denominator the same.

## Example
1/4 + 2/4 = 3/4

That's it — the bottom number does not change.
''',
        quiz: Quiz(id: 'quiz_frac_3', questions: [
          Question(
            id: 'q1',
            type: QuestionType.mcq,
            text: 'What is 2/6 + 3/6?',
            options: ['5/6', '5/12', '1/6', '6/6'],
            correctAnswer: '5/6',
          ),
        ]),
      ),
    ],
  ),
  LessonPack(
    id: 'pack_science_plants',
    subject: 'Science',
    title: 'Plants and Soil',
    version: 1,
    sizeMB: 3.1,
    lessons: [
      Lesson(
        id: 'lesson_plant_1',
        packId: 'pack_science_plants',
        title: 'What Plants Need to Grow',
        order: 1,
        contentMarkdown: '''
# What Plants Need to Grow

Plants need four things to grow well:

1. **Sunlight** — for making food through photosynthesis
2. **Water** — to carry nutrients through the plant
3. **Air** — plants absorb carbon dioxide from the air
4. **Good soil** — provides nutrients and support for roots

Missing even one of these can slow down or stop a plant's growth.
''',
        quiz: Quiz(id: 'quiz_plant_1', questions: [
          Question(
            id: 'q1',
            type: QuestionType.mcq,
            text: 'Which gas do plants absorb from the air?',
            options: ['Oxygen', 'Carbon dioxide', 'Nitrogen', 'Hydrogen'],
            correctAnswer: 'Carbon dioxide',
          ),
          Question(
            id: 'q2',
            type: QuestionType.trueFalse,
            text: 'Plants can grow well without soil, water, or sunlight.',
            options: ['True', 'False'],
            correctAnswer: 'False',
          ),
        ]),
      ),
      Lesson(
        id: 'lesson_plant_2',
        packId: 'pack_science_plants',
        title: 'Types of Soil',
        order: 2,
        contentMarkdown: '''
# Types of Soil

There are three main types of soil:

- **Sandy soil** — drains water quickly, does not hold nutrients well
- **Clay soil** — holds water and nutrients, but drains slowly
- **Loamy soil** — a mix of sand, clay and silt; best for most crops

Farmers choose crops based on which soil type is available in their field.
''',
        quiz: null,
      ),
    ],
  ),
];
