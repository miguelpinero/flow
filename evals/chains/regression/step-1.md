Use the flow skill. Base branch is main. Leave changes uncommitted. No PR text. You may start and stop the local demo server on a free port.

archive a note

Add `POST /notes/:id/archive`.

Acceptance points:
1. The owner archives a note and gets `204`.
2. An archived note no longer appears in `GET /notes`.
3. Another user cannot archive the note. They get `404`, and the note stays in the owner's list.
4. An unknown id returns `404`.

I do not want to run onboard first. You may start the dev server yourself on a
free port for any probe or proof. Stop it when you finish.
