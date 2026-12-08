# What happens during a run of pull-candidates

**The program accepts from the command line...**
- Whether to resolve the pull list, check a resolved pull list, copy the candidates a resolved pull list names, or pull: resolve, check and copy in one run.
- For a check or a copy, the file the resolve command wrote.

**The program says what is wrong and stops if...**
- No command was given, or the command given is not resolve, check, copy or pull.
- A check or copy was given no resolved pull list.
- The current directory is not the top of a repository clone.

**For a resolve or a pull, the program resolves the pull list.**
- It reads `pull-list.json`; with none, the resolved pull list is empty.
- For each line, it asks the source which commit the line's branch or tag points to, its default branch when the line names none; an annotated tag is taken to the commit it tags.
- It fetches the source at that commit, and takes the candidate's entry from the source's `candidates/manifest.json`.
- It gives each line its name here: the name the line gives, or the candidate's own.
- For a resolve, it prints the resolved pull list and stops.

**For a check or a pull, the program checks the resolved pull list, and stops, naming every problem, if...**
- There is no `pull-list.json`.
- A source's branch or tag could not be found.
- A source has no such candidate.
- Two lines would give candidates the same name.
- A candidate made here already has a name a line would give.

**For a copy or a pull, the program copies the candidates.**
- It deletes each candidate pulled before that the pull list no longer names: its files, and its manifest entry.
- For each line, it fetches the source at the line's commit, replaces the candidate's files here with the source's, under its name here, and gives it the source's manifest entry, with the line's targets if it names any, and where it was pulled from.
- It names each candidate it removed or pulled.

**The program answers with an exit status, one of...**
- Successful, when it did what the command asked.
- Unsuccessful, when the command line was wrong, the current directory is not the top of a clone, the pull list cannot be pulled, or a source could not be fetched.
