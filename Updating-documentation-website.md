The documentation website (https://docs.quanteda.io) should be build by the latest **quanteda** on CRAN to avoid confusion caused by different function specifications between the CRAN and Github versions. To ensure this, we separated the website to the `gh_pages` branch, which should only be rebuilt between updating CRAN and accepting new pull requests.

Building a website is simply to run `pkgdown::build_site()`. Once the website has been built, make a commit and push files in `/docs` to the `gh-pages` branch. This can be done by `git subtree push --prefix docs origin gh-pages`.

#### Workflow

1. Check if you are on the CRAN version by [commit IDs](https://github.com/quanteda/quanteda/releases)
2. Build website by `pkgdown::build_site()`
3. Stage all the files in `/docs` and make a commit
4. Push files to website branch by `git subtree push --prefix docs origin gh-pages`
5. Check [the version number in the reference](http://docs.quanteda.io/reference/index.html) is the same as [the latest CRAN version](https://cran.r-project.org/web/packages/quanteda/index.html)
6. Done

### Search function

This is a new feature of the latest **pkgdown** package that based on [DocSearch](https://community.algolia.com/docsearch/). We can customize: 

- Look and feel (https://community.algolia.com/docsearch/documentation/)
- Indexing (https://github.com/algolia/docsearch-configs/blob/master/configs/quanteda.json) 

Since indexing is done by the DocSearch server every 24 hours, we need to issue a pull requests to change the setting.
