# Corpus redesign

## Objectives

The current corpus core structure is a data.frame using row.names to record the docnames.  The new design has the following objectives:  
- to make the structure more relational, for efficiency - for instance storing document variables at the document level, not the text level, when these are different;  
- to make this relational structure easily moved to an out-of-memory relational database, for managing texts larger than memory; and . 
- to facilitate storing corpus objects as fully tokenized and annotated objects, do that this does not need to be done on the fly, and so that that **spacyr** can be more tightly integrated into **quanteda**.

## Operational principles

I want to redesign the corpus so that:

1.  The redesign should be transparent to the user, and all accessor and replacement functions should continue to work.  To the extent that our additional methods defined for a corpus (e.g. `tokens()`) rely on those accessor functions, they should all continue to work too.

2.  Although we will need to think of a way to store annotations in a `tokens` class, _for now_ we should keep this simple and use the same scheme as in:
    ```r
    spacy_parse("I'm reading a book on the train to Reading.", tag = TRUE) %>%
    as.tokens(include_pos = "tag")
    tokens from 1 document.
    ## text1 :
    ##  [1] "I/PRP"       "'m/VBP"      "reading/VBG" "a/DT"        "book/NN"     "on/IN"      
    ##  [7] "the/DT"      "train/NN"    "to/IN"       "Reading/NN"  "./."        
    ```

3.  Segments will be relational, although not fully normalized for convenience.  Some segments, like docvars, will be optional and only created and used if the relevant segmentation has been applied.

    This makes it possible to turn the text into a relational database object, which is one of the major objectives of the redesign.

    The alternative would be to define every segment id and just number them as NULL or 1, if a document remained entire texts.

4.  The tables will be data.table objects instead of data.frames, and **data.table** operations will be used to index the tables and perform joins.  This is one of the reasons we need the serial numbers, since the row ordering of data.tables is not stable following keying or merging.

## Draft object structure

### texts
- **`_docid`**
- `text`  
- `[paragraphserialno]`  sequentially numbered integer that restarts within `_docid`.  Only used if paragraphs could be identified.
- `[sentenceserialno]`  integer that restarts within \_docid.  Only used if sentences have been parsed or a `corpus_reshape(x, to = "sentence")` has been performed.
- `[tokenserialno]`  sequentially numbered integer that restarts within `_docid`, identifies the token.
- `[segmentserialno]`  sequentially numbered integer that restarts within `_docid`.  For custom segments only, for instance from `corpus_segment()`, and will act similar to `_segid` following the current `corpus_segment()` or `corpus_reshape()`.
- `[pos]`  optional Google universal POS tag
- `[tag]`  optional specific POS tag
- `[head_token_id]`  optional dependency parse information
- `[dep_rel]`  optional dependency parse information
- `[entity]`  optional named entity identifier

The idea is to make it possible to store:
* documents entirely, as they are now
* sentences, as from `corpus_reshape(x, to = "sentences")`
* tokens, with all of their annotation information

### documents

This replaces the docvars, document level meta docvars, and the rownames that currently store document names.  They are linked to the texts via `_docid` so that regardless of how the texts have been reshaped, we do not duplicate the document-level variables.  Any new variables that are specific to the reshaped document level will be in the document table, although we might provide a function to redefine documents, so that the text segment variables become the docvars and docmetadata.  (Or, there is a better scheme!)
- **`_docid`**  
- **`docname`**
- `[_metadoc1]`
- `[_metadoc2]`
_ ...
- `[docvar1]`
- `[docvar2]`
_ ...

### metacorpus
- list of corpus-level information
- segment current status


## How corpus operations would work

`texts(x, segmentlevel = c("document", "paragraph", "sentence", "token", "custom"))` - would concatenate the `texts[[texts]]` value depending on the `segmentlevel` value, much like the `texts(x, groups = ...)` does currently.

`docvars(x, segmentlevel)` would return the docvars at the document level or a custom level.  When docvars are propagated via `tokens()` or `dfm()` these will always be at the level corresponding to the documents defined for tokens or a dfm.

Similar `segmentlevel` operations would work for the `n*()` functions, `docnames()`, `as.characer()`, etc.

Some functions such as `corpus_sample()` would need thinking about.

Functions that take docvars as NSE arguments, e.g. `corpus_subset()` would work on the document level, but could also work on the segment level if the variable matched the segments.  Needs careful thought though.

---

# Older discussion (kept for temporary reference only)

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
