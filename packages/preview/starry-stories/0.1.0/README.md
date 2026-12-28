# starry-stories

Job interview stories, written as text, timed as speech.

Write each story once, in four parts: situation, task, action, result. The sheet does the rest.

- **It times you.** It counts the words and shows how long the story takes to say, and which part eats the time.
- **It shows the gaps.** One table says which story answers which of the usual questions, and which question has no story yet.
- **It reads along.** "We" more often than "I", a result with nothing in it that can be counted, a situation that takes half of the time: each gets one line under the story.
- **It makes cards.** Four cues for each story, to cut out and look at on the way there.

![Three interview stories with a time bar for situation, task, action and result, and the remarks under a weak draft](docs/stories.png)

## Start

```sh
typst init @preview/starry-stories:0.1.0
```

or in a file of your own:

```typ
#import "@preview/starry-stories:0.1.0": *

#show: sheet.with(
  name: "Robin Achterberg",
  role: "Backend developer",
  company: "Copperline Parcel",
  day: "Tuesday, 2:00 PM",
  ask: ("How does a change get from a laptop to your customers?",),
)

#story(
  "The migration that locked the orders table",
  fits: ("failure", "pressure"),
  cue: ("eleven minutes", "my change", "phone first", "backup test"),
  situation: [On a Tuesday afternoon I ran a migration, and it locked the orders table.],
  task: [Nobody could print a label. It was my change, so it was mine to fix.],
  action: [I stopped it, phoned the warehouse lead, and rewrote it in small batches.],
  result: [We lost eleven minutes. The new test has caught two slow ones since.],
)
```

![The first page: the stories with their times, and a table that shows which question has no story](docs/overview.png)

## The sheet

| Parameter | What it does | Default |
|---|---|---|
| `name`, `role`, `company`, `day` | the head of the first page | `none` |
| `ask` | your questions for them, as an array of strings | `()` |
| `pace` | how fast you talk, in words a minute | `140` |
| `limit` | the longest a story may take, in seconds | `120` |
| `notes` | the remarks under each story | `true` |
| `questions` | the questions of the table, as a dictionary | `usual-questions` |
| `paper`, `accent` | the paper size and the color | `"us-letter"`, a blue |

## A story

`story(title, situation: [], task: [], action: [], result: [], fits: (), cue: ())`

`fits` takes keys of the questions: `failure`, `conflict`, `pressure`, `problem`, `leadership`, `change`, `learning` and `proud`. `cue` takes up to four short strings for the card. Without it the card shows the first words of each part.

## Your own questions

```typ
#import "@preview/starry-stories:0.1.0": *

#show: sheet.with(questions: (
  ..usual-questions,
  owner: "Tell me about something you owned from start to end.",
))

#story(
  "The billing job",
  fits: ("owner",),
  situation: [Nobody knew who the billing job belonged to.],
  task: [I took it, because I was the one it woke up.],
  action: [I wrote down what it does, deleted what nobody read, and put my name on it.],
  result: [It has not woken anybody since March.],
)
```

## What it can't do

The remarks are rules of thumb, and they read English. For another language, set `notes: false`. The time is counted from the words, so it can't know that you pause, or that you get faster when you're nervous. Say each story out loud twice with a clock.

The person and the stories in the template are made up. Yours shouldn't be: a story that didn't happen falls apart at the second question.

Would you rather fill in a sheet by hand? The [printable version](https://interviewwhisperer.app/star-method-worksheet) is free, as a PDF, a Word file and a Google Doc.

## License

MIT-0. Use the text and the layout as you like, also without a word about where they come from.
