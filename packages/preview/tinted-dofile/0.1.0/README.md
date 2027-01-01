# tinted-dofile

Syntax highlighting for Stata code in Typst. It colors raw blocks tagged
`stata`, `do` or `ado`. It does not run code.

## Usage

````typ
#import "@preview/tinted-dofile:0.1.0": stata
#show: stata

```stata
* Estimate by group
sysuse auto, clear
regress price mpg weight if foreign == 1, vce(robust)
```
````

## Coverage

Comments, strings, compound quotes, local and global macros, numbers, operators,
function calls and common commands. Not every Stata command is colored, and the
default theme does not color local macros outside strings.

Stata is a registered trademark of StataCorp LLC. This package is independent.
