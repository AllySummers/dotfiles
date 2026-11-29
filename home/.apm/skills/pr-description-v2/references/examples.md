# Sample PR descriptions

These fictional drafts assume the stated facts are supported. The bold text is the PR title. The Markdown blocks show the body a reviewer would see.

## A small tooling fix

**Keep redirected search output readable by scripts**

```markdown
## Overview

Redirected search results now contain plain filenames.

### Why?

Scripts read each line as a filename. A color code embedded in a name can make a valid file impossible to open.
```

## A UI decision a reviewer can see

The template asks for a summary and a Screenshots section. It allows the summary to be titled Overview. The author requested a before/after comparison and will supply both captures.

**Keep report filters when returning from a result**

```markdown
## Overview

Report filters now follow browser navigation.

- Back restores the filters from the report list.
- Opening Reports from the main navigation starts a fresh search.

### Why?

Reviewers often open several reports from the same search. Returning from the first report cleared the filters, so they had to rebuild the search each time they wanted to open the next result.

### Approach

The filter selection belongs to the browser history entry. That lets Back resume a particular search without carrying its filters into a new one.

### Screenshots

Before — Back opens the full report list.

TODO screenshot: report list after returning from a result with the Owner filter cleared

After — Back returns to the filtered list.

TODO screenshot: the same list with the original Owner filter selected

### Testing

The end-to-end tests open a report from an owner-filtered list, go Back, and check both the selected owner and the visible reports. A separate case opens Reports from the main navigation and checks that all owners are shown.
```

## A caller needs one example

This template requires Motivation and API changes as top-level headings. Overview still comes first, and the two required sections carry the rationale and implementation details.

**Let export clients honor the retry delay**

```markdown
## Overview

Rate-limited export clients receive a retry delay with the 429 response.

## Motivation

When the export queue fills up, clients receive a 429 but have no way to tell how long to wait before trying again.

## API changes

`Retry-After: 30` tells a client to wait 30 seconds before trying again. We chose the seconds form so clients can use the delay even if their clocks disagree with the server. [Retry-After formats in RFC 9110](https://www.rfc-editor.org/rfc/rfc9110.html#section-10.2.3)
```

## A performance claim with a meaningful limit

**Start CSV downloads while rows are still being read**

```markdown
## Overview

The browser receives each batch of CSV rows as it becomes available.

### Why?

Large exports previously buffered every row before sending any data. Users waited for the entire query before they saw their download start.

### Testing

The integration test pauses the second batch and checks that the client can already read rows from the first.

On the same 10,000-row staging export, the first bytes arrived after 0.7 seconds, down from 4.2 seconds. This measures the initial wait. Total download time is still an open question.
```

## A design tradeoff in internal tooling

**Give each CI job its own browser test database**

```markdown
## Overview

- Give each parallel CI job its own browser test database.
- Limit fixture cleanup to the job that created the data.

### Why?

Parallel CI jobs have been deleting each other's fixtures. A browser test can create a record and then fail to open it because another job has already cleaned it up.

### Approach

A database per job isolates the jobs that run concurrently. Tests within a job run sequentially, so they can share the same database and pay the setup cost once.

### Testing

The integration test opens two job databases and creates a report in each. After it runs cleanup for the first job, it queries Postgres to check that the second job's report is still there.
```

## Short Testing sections

Each of these belongs to a different fictional PR. Choose the detail that shows how the tests validate the intended behavior.

- **URL matching.** The unit tests accept report URLs with and without a trailing slash or query string. They reject a different host and the longer path `/reports-archive`, which used to match the same prefix.
- **Database writes.** The integration test submits the same event twice, then reads the rows back from Postgres. It checks that exactly one event was stored and that the account balance changed only once.
- **Browser rendering.** The browser component test renders a failed save, checks that the error appears beside the email field, and verifies that the address the user typed is still in the input.
