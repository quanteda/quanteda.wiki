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

![corpus_design](https://user-images.githubusercontent.com/2182246/46643209-0e6ee580-cb49-11e8-85c7-5d1886532888.png)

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
