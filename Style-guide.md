### Source files
* Source files use the extension .R (not .r).
* In general we have one function per .R file, although closely related functions (e.g. translation) are grouped in single .R files.
* Use meaningful lowercase names for source fileswith words separated by hyphens e.g. count-syllables.R

### Function and Variable names
* camelCase for function names and variable names.
* Only use dot.separated names when syntactically meaningful (i.e. s3/generic methods)
* Use short variable names for very local or temporary variables, and longer explanatory names otherwise. 
* Use <-, not =, for assignment.

### Braces 
An opening curly brace should never go on its own line and should always be followed by a new line; a closing curly brace should always go on its own line, unless followed by else. Always indent the code inside the curly braces.

### # Formatting
Put spaces around operators to aid expression readibility: see sections 3 and 4 here http://cran.r-project.org/web/packages/rockchalk/vignettes/Rstyle.pdf
use 4 spaces (no tabs!) for indentation