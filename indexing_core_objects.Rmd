# Indexing core objects

In the table below, the first row for each object class is the < 2.0 version, and the second row is the proposed 2.0 change.

| object     |             `$`             |                         `[`                        |          `[[`          |              `[ , ]`              |
|------------|:---------------------------:|:--------------------------------------------------:|:----------------------:|:---------------------------------:|
| character  |              --             |     index by integer, logical, or element name     |           --           |                 --                |
|            |              --             |                       (same)                       |           --           |                 --                |
| corpus     | access corpus  list element |                     `texts(x)[`                    |      `docvars(x)[`     |                 --                |
|            |    _return single docvar_   |   _index corpus by integer,  logical, or docname_  |    _new_ `texts(x)[`   |                 --                |
| tokens     |           `$.list`          |                  `[.list` (tokens)                 |  `[[.list` (character) |                 --                |
|            |    _return single docvar_   |                       (same)                       |         (same)         |                                   |
| dfm        |              --             | _index dfm (rows) by integer, logical, or docname_ |           --           | `[.matrix(x, i, j, drop = FALSE)` |
|            |    _return single docvar_   |                       (same)                       |           --           |               (same)              |
| fcm        |              --             |                     same as dfm                    |           --           | `[.matrix(x, i, j, drop = FALSE)` |
|            |              --             |                      disable?                      |                        |               (same)              |
| dictionary |           `$.list`          |                `[.list` (dictionary)               | -`[[.list` (character) |                 --                |
|            |            (same)           |                       (same)                       |         (same)         |                                   |
