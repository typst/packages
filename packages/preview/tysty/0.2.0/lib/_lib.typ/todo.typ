#import "record.typ": record
#import "enum.typ": enumerator
#import "util.typ": _match

#let _status = enumerator(
  "make a plan",
  todo: record(
    opened: datetime,
    scheduled: datetime,
    deadline: datetime,
  ),
  "in progress",
  wip: record(
    opened: datetime,
    started: datetime,
    deadline: datetime,
  ),
  "waiting for information",
  waiting: record(
    opened: datetime,
    started: datetime,
    suspended: datetime,
    deadline: datetime,
    reason: str,
  ),
  "everything done",
  done: record(
    opened: datetime,
    started: datetime,
    closed: datetime,
  ),
  "due to some reason, we must give up",
  failed: record(
    opened: datetime,
    started: datetime,
    closed: datetime,
    deadline: datetime,
    reason: str,
  ),
  "due to some reason, it is less necessary",
  deferred: record(
    opened: datetime,
    started: datetime,
    deferred: datetime,
    deadline: datetime,
    reason: str,
  ),
  "due to some reason, it is no need to start",
  cancelled: record(
    opened: datetime,
    closed: datetime,
    reason: str,
  ),
  "due to some reasom, it opened again",
  restart: record(
    opened: datetime,
    reason: str,
  ),
)

#let _kinds = enumerator(
  normal: record(
    status: _status,
    history: array, // array of status
  ),
  repeated: record(
    start: datetime,
    period: duration, //
    times: int, // 0 means forever
    freq: int, // per `freq` day
  ),
  summary: record(
    format: str,
  ),
)

#let _task = record(
  label: label,
  title: content,
  priority: int,
  deps: array, // Labels of prerequisite tasks.
  kind: _kinds,
)

#let _expected = enumerator(
  todo: record(
    opened: datetime,
    scheduled: datetime,
    deadline: datetime,
  ),
  wip: record(
    started: datetime,
  ),
  waiting: record(
    suspended: datetime,
    reason: str,
  ),
  done: record(
    closed: datetime,
  ),
  failed: record(
    closed: datetime,
    reason: str,
  ),
  deferred: record(
    deadline: datetime,
    deferred: datetime,
    reason: str,
  ),
  cancelled: record(
    closed: datetime,
    reason: str,
  ),
  restart: record(
    opened: datetime,
    reason: str,
  ),
  repeated: record(
    start: datetime,
    period: duration,
    times: int,
    freq: int,
  ),
  summary: record(
    format: str,
  ),
)

// Helpers describe only the fields supplied at this transition.
#let todo(opened, scheduled, deadline) = (_expected.todo)(opened: opened, scheduled: scheduled, deadline: deadline)
#let wip(started) = (_expected.wip)(started: started)
#let waiting(suspended, reason) = (_expected.waiting)(suspended: suspended, reason: reason)
#let done(closed) = (_expected.done)(closed: closed)
#let failed(closed, reason) = (_expected.failed)(closed: closed, reason: reason)
#let deferred(deadline, deferred, reason) = (_expected.deferred)(deadline: deadline, deferred: deferred, reason: reason)
#let cancelled(closed, reason) = (_expected.cancelled)(closed: closed, reason: reason)
#let restart(opened, reason) = (_expected.restart)(opened: opened, reason: reason)
#let repeated(start, period, times, freq) = (_expected.repeated)(start: start, period: period, times: times, freq: freq)
#let summary(format) = (_expected.summary)(format: format)

#let mktask(label, priority: 0, supplied, ..status, deps: auto, title) = {
  let deps = if deps == auto { () } else { deps }
  assert(_match(array, deps), message: "task deps must be an array of labels or auto")
  for dependency in deps {
    assert(_match(std.label, dependency), message: "task dependencies must be labels")
  }
  assert(status.named().len() == 0, message: "task expects positional state declarations")
  let declarations = (supplied,) + status.pos()
  for expected in declarations {
    assert(_match(_expected, expected), message: "task expects declarations from its state helpers")
  }
  let kind = if supplied.variant in ("repeated", "summary") {
    assert(status.pos().len() == 0, message: "repeated and summary tasks accept only one declaration")
    (_kinds.new)(supplied.variant, ..(supplied.payload.fields)())
  } else {
    let history = ()
    for expected in declarations {
      assert(
        not (expected.variant in ("repeated", "summary")),
        message: "repeated and summary declarations cannot be mixed with task states",
      )
      let provided = (expected.payload.fields)()
      let previous = if history.len() == 0 { (:) } else { (history.last().payload.fields)() }
      let fields = (:)
      for (name, ty) in _status._variants.at(expected.variant)._fields {
        assert(
          name in provided or name in previous,
          message: "discontinuous transition to " + expected.variant + ": missing " + name,
        )
        fields.insert(name, if name in provided { provided.at(name) } else { previous.at(name) })
      }
      history.push((_status.new)(expected.variant, ..fields))
    }
    let current = history.pop()
    (_kinds.normal)(status: current, history: history)
  }
  let value = (_task.new)(label: label, title: title, priority: priority, deps: deps, kind: kind)
  [#metadata(value)<tysty-todos>]
}

#let todos() = query(<tysty-todos>).map(item => item.value + (loc: item.location()))
#let todoref(label) = todos().filter(item => item.label == label)
