# Proposal for changing docvars

Following team discussions (2018-04-10), here's a proposal for a way to replace the current approach to recording docvars in corpus, tokens, and dfm objects.

## Core objects

### corpus objects

The core internals of the corpus would change to the following:

* `documents`, a data.table containing:
    - `docname`, (character), a unique identifier for each document, and "primary key" for the `documents` data.table
    - `segid`, (integer), an identifier for the segment that this document represents from `docvars$docid`
    - `text` (character), containing the text of each document.
    - `docvarid` (integer), a foreign key to the `docvars` table.  


* `docvars`, a data.table containing:
    - `docname`, a primary key for the `docvars` data.table and the link to the `documents` table.
    - `docid`, an identifier for each original document (similar to `_docname` created after using `corpus_reshape()` currently).
    - a series of additional variables providing the actual document variables.

But we need to think more about the docname/docid relationship and whether this is the best combination of normal form and efficiency.

### tokens objects

The core of a tokens object would consist of:

*   current list + types: a list of integers mapped to the `@types slot`, as used currently, but with enforcement of whose name must be unique.  Since R's `list` class does not require element names to be unique, we would need to enforce this through the S4 system using validators.  (There is already weak enforcement of this via the data.frame constraint of not allowing unique row.names, but once we abandon the data.frame docvars structure, we will need to enforce this differently.)

*   `docvars`, a data.table containing the same information as in a corpus object, but with the `docname` keyed to the list element name.

### dfm objects

The core of the dfm object would consist of:

*   current `dgCMatrix`, with the docnames as rows, but not unique.  Unlike the corpus and tokens objects, a dfm could have multiple rows with the same name, just as can a matrix or (sparse) Matrix object.  Each docname would link to a unique entry in the `docvars` data.table, recording the docvars for that docname.

*   `docvars`, a data.table containing the same information as in a corpus object, but with the `docname` keyed to dfm rowname.

    This table would only record docvars for which some docname exists in the dfm, so once a document is completely removed from a dfm (by `[.dfm` or `dfm_subset()` then its docvar would be dropped from this table.

## When corpus is already tokenized

This scheme should be flexible enough to handle the case of a pre-tokenized corpus, such as that returned by `spacyr::spacy_parse()`.

In this case, we would add a new field "token_id" to `documents`, and use `segid` to record the sentence_id.  So we would have the slightly modified:

* documents`, a data.table containing:
    - `docname` (character), a unique identifier for each document, and "primary key" for the `documents` data.table
    - `segid` (integer), corresponding to `sentence_id`
    - `token_id` (integer), a new identifier for each token
    - `text` (character), containing the text of each document.
    - `docvarid` (integer), a foreign key to the `docvars` table.  

and:

* `types`, a "levels" style character vector mapped to the `token_id` in the same way that the `types` attribute currently works in a tokens class object.

## Format of the `docvars()` return

We would return a tibble, rather than a regular data.frame, after reassembling the data to look like the current data.frame returned from `docvars()`, but without the row names.

A corpus object could still be created with a data.frame, and assignment via `docvars<-.corpus()` could still be performed using a data.frame, but then `docvars.corpus()` would return it as a tibble.
