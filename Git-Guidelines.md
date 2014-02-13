This note is to help contributors use barely enough git to get through the process of contributing to the project on github. 

The instructions here refer to command line operation of git. If you're using a gui client or RStudio's git interface it might be easier and require fewer operations. See the specific client's documentation for details, but they should have buttons that roughly corresponed ot the commands mentioned below. Here are some gui clients:

http://mac.github.com/

http://windows.github.com/

http://www.rstudio.com/ide/docs/version_control/overview

Getting started:

To create a copy of quanteda as a local git repository, use the command clone

http://git-scm.com/book/en/Git-Basics-Getting-a-Git-Repository#Cloning-an-Existing-Repository


Branches:

There are two permanent branches for the project, one called 'master' and one called 'dev'. The 'master' branch is a live current release, in the sense that anyone who lands on our github page and follows the instructions will end up with this copy of quanteda. For that reason, we don't want to make changes to the master branch until we have at least run through a few basic example like the one on the readme.

So, for new features and ongoing development, please work on the 'development' branch.

To see what branches there are, and which one you're on use:

git branch

To see what branch you're on, and what changes you have made, use

`git status`

To switch to a branch, use

`git checkout nameofbranch`


Once you've switched to the dev branch, pull the latest changes from github (the clone command should have automatically set up github as your remote repository:

`git pull`

Make the changes you would like to make. See the suggested [development workflow](https://github.com/kbenoit/quanteda/wiki/Development-workflow) for one way to develop and document new code.

Add the changes to your next commit, and then commit them:

git add -A

(The -A option here indicates that git will add all changed files and remove and deleted ones)

git commit -m 'this is my commit message'

Leave an explanatory message with each commit.

When you are ready 

Useful resources: 

http://git-scm.com/book 