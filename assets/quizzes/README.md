# Quiz asset structure

Keep one JSON file for each paper or quiz, grouped by subject and paper type:

```text
assets/quizzes/
  mathematics/
    past_papers/
      mathematics-past-2024.json
    practice_papers/
      <resource-id>.json
  biology/
    past_papers/
      <resource-id>.json
    practice_papers/
      <resource-id>.json
  chemistry/
    past_papers/
      <resource-id>.json
    practice_papers/
      <resource-id>.json
```

Use the resource's unique ID as its quiz filename. In
`assets/catalog/resources.json`, set that resource's `quizPath` to the JSON
file. Leave `quizPath` out when a resource does not have a quiz yet.

Each quiz JSON contains a `quizId`, `title`, and `questions` array. Every
question needs a unique `questionId`, `questionText`, an `options` array, and
`correctOptionId` matching one of that question's `optionId` values. Add each
new quiz directory to the Flutter asset list in `pubspec.yaml`.
