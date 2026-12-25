# Publish HealthPulse India from Windows

Use VS Code to publish the source and RStudio to run the live Shiny app. Both should open the same folder containing app.R. Publishing to GitHub does not automatically update shinyapps.io.

## 1. Prepare the local project

If you have the working project, extract the update ZIP first. Copy its contents, including the two dotfiles and docs folder, alongside app.R. Back up any edited README or Git settings before merging. If you use the complete ZIP instead, extract it and open the included HealthPulse.Rproj.

Stop the running application. In the RStudio Console, run:

```r
source("06_test_website.R")
source("deploy.R")
```

Expect the chart and model checks to pass and 28 files to be ready. No upload happens here.

## 2. Publish the code

1. In VS Code, open the HealthPulse folder and press Ctrl+Shift+G. Choose **Initialize Repository** if needed. If this folder already has a remote, check its destination with git remote -v before pushing.
2. Review the changes, including README.md and docs/images. Keep data, models, results and www. Exclude personal data, account tokens, .Rhistory, .Renviron, rsconnect and .Rproj.user. Git ignores do not remove previously tracked files.
3. Stage the reviewed files and commit with the message **Add HealthPulse India Shiny app, trained classifiers and historical evaluation**.
4. Select **Publish to GitHub** and sign in through GitHub. Use **healthpulse-india** for the name. Choose private for review or public for your portfolio. Verify the README and images on the repository page.
5. Suggested description — Interactive R Shiny lab comparing classifiers on synthetic profiles and evaluating forecasts against historical Indian health data.
6. Suggested topics — r, shiny, caret, plotly, ggplot2, machine-learning, data-visualization, classification, regression.

If Git asks for your identity, set your name and verified email in the project terminal with git config user.name and git config user.email. Your GitHub no-reply email is an option for public commits.

## 3. Connect a free hosting account

Create or log into a free account at https://www.shinyapps.io/. Choose your account name. The live site will be public. Check the current allowance before publishing. Use fictional demo inputs only.

In the RStudio Console run:

```r
install.packages("rsconnect", repos = "https://cloud.r-project.org")
```

Connect through RStudio's Publishing account settings or use the shinyapps.io dashboard under your profile, then Tokens. Copy the full setAccountInfo command with the secret revealed into your own local R console only. Never paste tokens into project files, chat, screenshots or commits. If a secret is exposed, revoke it and issue a new one.

Verify with:

```r
rsconnect::accounts(server = "shinyapps.io")
```

## 4. Deploy from the RStudio Console

```r
source("deploy.R")
publish_healthpulse()
```

Only the second command publishes. It sends the 28 listed runtime files, including the trained RDS files. Keep the console open until deployment finishes. If more than one account is configured, use publish_healthpulse(account = "your-account"). If the default name belongs to a different app on your account, choose a unique name with publish_healthpulse(name = "healthpulse-india-demo"). Use the same account and name for later updates.

## 5. Verify the public URL

- Copy the actual link returned by the deployment. Open it in a private browser window.
- Load a fictional diabetes example and run KNN. Then switch to COVID-19, load the example and run Random Forest.
- Open the heatmap, select Gujarat in the line chart, and confirm the model comparison and CSV download work.
- Add the URL to GitHub's About website field. Add a Markdown Live demo link near the top of README.md and commit that change.
- Monitor active hours in the hosting dashboard. An idle free app may take time to restart. Do not add a keep-alive job.

## Troubleshooting

- If app.R cannot be found, open the .Rproj file and check getwd().
- If a model is unavailable, verify the eight named files in models/ and run source("06_test_website.R").
- If the host reports a package or R version problem, inspect the build log for the first failing package. For a runtime error, open the application logs in your dashboard. Share only redacted error lines.
- If deployment fails because of account limits, check your active applications and monthly usage before making changes.

[VS Code publishing](https://code.visualstudio.com/docs/sourcecontrol/repos-remotes) · [Posit setup](https://docs.posit.co/shinyapps.io/guide/getting_started/) · [Deployment options](https://rstudio.github.io/rsconnect/reference/deployApp.html)
