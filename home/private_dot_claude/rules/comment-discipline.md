Write a code comment only when it states a constraint or non-obvious fact the code itself cannot show. Try to keep it to one or two short lines, only make it longer if absolutely necessary.

Never encode conversation decisions or iteration history into comments. A comment explaining what the code *no longer* does, or where a removed capability now lives, is tied to a historical blip and is meaningless to a future reader.

Test before writing: would a reader who never saw this session, seeing only the current code, need this comment — or even understand why it's there? If the file has no visible controls for X, nobody assumes X is managed there, so don't write "X is managed elsewhere".

Rationale that constrains the code goes in the documentation; the history of a change goes in the commit message. After any edit, reread the comments added and delete every one that narrates the change, references what was there before, or restates what the names already say.
