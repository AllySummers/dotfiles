# Sample PR descriptions

These fictional drafts assume the stated facts are supported. Adapt them to the repository template. The bold titles below represent PR titles, separate from the bodies.

## A small tooling fix

**Keep redirected search output readable by scripts**

Scripts that redirect search results to a file can fail to parse names containing terminal color codes. Search now adds color only when its output goes to an interactive terminal.

## A UI decision a reviewer can see

In this draft the author requested a before/after comparison and will supply both captures.

**Keep report filters when returning from a result**

Reviewers often open several reports from the same search. Returning from the first report used to clear the filters, so they had to rebuild the search to open the next one. Back now restores those filters. Opening Reports from the main navigation still starts a fresh search.

Before — Back opens the full report list.

TODO screenshot: report list after returning from a result with the Owner filter cleared

After — Back returns to the filtered list.

TODO screenshot: the same list with the original Owner filter selected

## A caller needs one example

**Let export clients honor the retry delay**

When the export queue fills up, clients receive a 429 but have no way to tell when capacity might return. The response now includes a retry delay in seconds. For example, `Retry-After: 30` tells a client to wait 30 seconds before trying again. Existing clients can continue handling the 429 as they do today.

## A performance claim with a meaningful limit

**Start CSV downloads while rows are still being read**

Large exports previously buffered every row before sending any data, leaving users waiting for the download to start. Streaming each batch lets the browser start receiving the file while the export is still running.

On the same 10,000-row staging export, the first bytes arrived after 0.7 seconds, down from 4.2 seconds. This measures the initial wait. Total download time is still an open question.

## A design tradeoff in internal tooling

**Give each CI job its own browser test database**

Parallel jobs have been deleting each other's fixtures, leaving browser tests failing on records they just created. Each job now gets its own database. Tests within a job can share that database because they run sequentially.
