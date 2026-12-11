# UrbanYog WhatsApp dashboard

One page for everything on WhatsApp: home (campaigns and flows together),
campaign schedule, campaign results and flow results. Hosted on GitHub Pages.

- `docs/index.html` is the dashboard.
- `docs/data/*.csv` holds the numbers. `docs/data/updated.json` says when they were pulled.
- `docs/data/plan.json` is the campaign schedule (`campaigns`), what was removed
  from it (`cut`) and the festive message for each flow (`flowTemplates`).
  `"proposed": true` marks a plan that isn't approved yet.
- `publish.sh` copies fresh CSVs into `docs/data` and pushes them to GitHub.

## How it stays up to date

KwikEngage needs a login, and its login token expires after 7 days, so GitHub
can't fetch the data by itself. Instead, the scheduled Claude task
"urbanyog-whatsapp-dashboard-refresh" reads KwikEngage through your logged-in
Chrome at 1 PM and 9 PM, then runs `publish.sh`. GitHub Pages republishes the
site a minute or two after each push.

It updates only while this Mac is awake and you're logged in to KwikEngage in
Chrome. The line under the dashboard's title shows when the data was last
updated, and turns red if that was more than 14 hours ago.

## One-time setup

1. **Create the repository**: go to https://github.com/new, name it
   `whatsapp-dashboard`, choose **Public**, and leave every "Add ..." box
   unticked (no README, no .gitignore, no license). Click **Create repository**.
2. **Create an access token** so this Mac can push to it: go to
   https://github.com/settings/personal-access-tokens/new
   - Token name: `whatsapp-dashboard Mac`
   - Expiration: the longest it allows (you'll redo this step when it expires)
   - Repository access: **Only select repositories** → `whatsapp-dashboard`
   - Permissions → Repository permissions → **Contents: Read and write**
   - Click **Generate token** and copy it.
3. **First push**: in Terminal, run:

   ```bash
   cd ~/Desktop/whatsapp-dashboard && git push -u origin main
   ```

   When asked, enter your GitHub username (`nidhi102001`) and paste the token
   as the password. macOS saves it in your Keychain, so the scheduled task can
   push from then on.
4. **Turn on Pages**: in the repository, go to Settings → Pages. Under "Build and
   deployment", set Source to **Deploy from a branch**, Branch to **main** and
   folder to **/docs**, then click **Save**.

The dashboard is then at https://nidhi102001.github.io/whatsapp-dashboard/
(the first publish takes a minute or two).

## Who can see it

GitHub Pages on a free plan needs a public repository. Anyone with the link can
open the dashboard, and anyone can read the CSV files and their past versions
in the repository. The page asks search engines not to list it, but that
doesn't make it private.
