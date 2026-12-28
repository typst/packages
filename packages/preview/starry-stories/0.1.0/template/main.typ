#import "@preview/starry-stories:0.1.0": *

// The person, the company and the stories are made up. Write your own:
// a story that didn't happen falls apart at the second question.

#show: sheet.with(
  name: "Robin Achterberg",
  role: "Backend developer",
  company: "Copperline Parcel",
  day: "Tuesday, 2:00 PM",
  ask: (
    "What did the last person in this job find hardest in the first month?",
    "How does a change get from a laptop to your customers?",
    "What should be different in this team after a year with me?",
  ),
)

#story(
  "The migration that locked the orders table",
  fits: ("failure", "pressure"),
  cue: ("eleven minutes, a Tuesday", "nobody prints a label", "phone first, then small batches", "backup test, two caught since"),
  situation: [
    I was the second backend developer at a parcel company with about forty people. On a Tuesday afternoon I ran a migration on the orders table, and it locked the table.
  ],
  task: [
    Nobody in the warehouse could print a label. It was my change, so it was mine to get them moving again, and to make sure that it couldn't happen twice.
  ],
  action: [
    I stopped the migration first and phoned the warehouse lead, because she doesn't read our chat. Then I looked at what I had missed. I had tested on a copy with two thousand rows, and the real table has nine million. So I rewrote it: add the column empty, fill it at night in small batches. And I put one line on our release list. Every migration runs once on last night's backup before it goes out, with a clock.
  ],
  result: [
    We lost eleven minutes and about 300 labels, and those went out the same evening. The line is still on the list. It has caught two slow migrations since.
  ],
)

#story(
  "The reviews that took four days",
  fits: ("conflict", "leadership", "change"),
  cue: ("four days for nine lines", "not the lead, but tired of it", "count, then two halves", "one day, his idea in the end"),
  situation: [
    In my last team a code review took four days on average, and two of us had stopped asking for them.
  ],
  task: [
    I wasn't the lead. But I had just waited a week for nine lines, and I wanted answers on the same day.
  ],
  action: [
    First I counted. I went through three months of pull requests and wrote down the size and the wait. The big ones waited, the small ones didn't. A colleague thought that more reviewers would fix it, and I disagreed. So we tried both for two weeks. His half of the team got a second reviewer, my half got a limit of 200 lines, and I kept the table where everybody could see it.
  ],
  result: [
    The small ones went from four days to one. The second reviewer changed nothing. And he was the one who asked for the limit in the whole team.
  ],
)

// A first draft, left weak on purpose. Compile it and read what the sheet says about it.
#story(
  "The report that ran all night",
  fits: ("problem",),
  situation: [
    Our finance team needed a report every morning, and it ran for seven hours every night. When it broke, which was about twice a week, somebody had to start it again by hand, and finance got it after lunch.
  ],
  task: [
    We had to make it faster.
  ],
  action: [
    We looked at the queries, and we found a lot of them. We decided to rewrite the worst ones, and we added some indexes.
  ],
  result: [
    It was a lot faster, and everybody was happy.
  ],
)
