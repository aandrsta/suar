<img src="assets/brand/logo.png" width="96" alt="Suar lighthouse">

# Suar

> the lighthouse is green. why did the last ship turn back?

**Suar** is a pixel art RPG for Android that teaches Web Dev and DevOps in Indonesian. you're the new keeper on the Nara islands, and Nila just handed you the night shift log.

```text
07:10 GET /health 200
07:11 GET /index.html 404
```

the keeper checked the light. the captain needed the map. both of them were telling the truth.

that's your first DevOps quest. choose **Web Dev** instead and Nila needs you to build a news site for the harbor.

pick a path in your profile or switch at the top of the map. your last choice is saved. each path has its own XP, quest progress, journal, portfolio and interview practice. existing saves open in DevOps.

<p align="center">
  <img src="docs/images/map.png" width="30%" alt="The keeper and the lighthouse at Pos Jaga">
  <img src="docs/images/study.png" width="30%" alt="Peta belajar showing the first Linux quests">
  <img src="docs/images/mq3.png" width="30%" alt="MQ-3 lesson on processes and local ports">
</p>

## web dev · build Kabar Nara

work through **17 quests and 50 questions** across four chapters. the lessons, story and labs are original to Suar. the sequence follows [WPU’s Tutorial Laravel 11](https://www.youtube.com/playlist?list=PLFIM0718LjIW1Xb7cVj7LdAr32ATDQMdr). the labs use [Laravel 13](https://laravel.com/docs/13.x/installation), PHP 8.3–8.5, Composer 2 and PDO SQLite. start with **Redaksi Nara → Kabar pertama** in an empty practice folder. keep the same Laravel project throughout.

| chapter | what you'll build |
| --- | --- |
| 01 · Redaksi Nara | print a PHP array, start Laravel, add a route and render a Blade view |
| 02 · Balai Cetak | share a layout, display a list, separate the model and migrate a table |
| 03 · Rumah Penulis | save Eloquent models, generate sample posts and link authors and categories |
| 04 · Menara Kabar | seed reports, measure query counts and keep search filters across pages |

<p align="center">
  <img src="docs/images/web.png" width="30%" alt="Web Dev selected on the Redaksi Nara map">
  <img src="docs/images/web-study.png" width="30%" alt="The PHP and Laravel study map with optional WPU videos">
</p>

## devops · one little service, eight lighthouses

you'll spend the whole campaign looking after **Suar**, a tiny harbor website with a route map and a health check. it starts out as two files on your laptop. by the last chapter, you'll have shipped a bad release, figured out who it affected, and brought the right map back online.

| chapter | what you'll do on shift |
| --- | --- |
| 01 · Pos Jaga | read logs, write a Bash check, and find the process holding a port |
| 02 · Arsip Pasang | use Git to undo a broken change while keeping a teammate's fix |
| 03 · Selat Kabut | work out whether a request failed at the hostname, port, or HTTP path |
| 04 · Galangan Peti | package Suar with Docker and trace a request into Nginx |
| 05 · Gerbang Besi | build a CI check and catch a job that reports success when the test fails |
| 06 · Menara Kembar | run two versions side by side and practice rolling back |
| 07 · Balai Gema | turn access logs into an error rate and explain what the number leaves out |
| 08 · Suar Utama | investigate a map that returns `200 OK` but sends ships to the wrong island |

## how to play DevOps

keep your phone next to your Linux terminal. open **Pos Jaga → Buku piket** and give yourself about 25 minutes. use an empty practice folder such as `~/projects/devops-notes-api`, separate from this Flutter repo.

1. **read the case.** make a prediction before you run the command.
2. **try it on your laptop.** compare your output with *Cek hasil*. if something looks off, open *Hasilmu berbeda?* for a clue.
3. **answer the quiz on your phone.** choose an answer or type a short result. the last correct answer saves your XP and marks the quest complete.

the app checks your answers. it can't see your terminal, so keep your commits, runbook, and incident notes in your own lab repo.

## how progress works

- **43 DevOps quests and 124 questions** — 17 main quests, 8 dungeons, and 8 boss fights make up the story. take a detour for 9 side quests and a GitHub Actions bounty.
- **a study map** — tap the graduation cap to find the six DevOps starter quests or all 17 Web Dev quests. lessons are built in, with optional links for deeper reading.
- **a keeper's journal** — revisit attempts, jot down what went wrong, and copy a summary of your progress. finish the last boss to unlock interview practice.
- **offline play** — lessons, quizzes, and saves live on your device. no account required. external links, installing Laravel dependencies, image downloads for Docker labs, and remote GitHub exercises need internet access.

your progress lives in SQLite. uninstalling the app or clearing its data can erase your save. the journal summary is for reading and sharing. it cannot restore a save.

## running it locally

look for an Android APK on the [releases page](https://github.com/aandrsta/suar/releases), or run the app from source with Flutter, the Android SDK, and JDK 17. development uses Flutter 3.50.1 and Dart 3.14.

```sh
flutter pub get
flutter devices
flutter run -d <device-id>
```

### tests

```sh
dart format --output=none --set-exit-if-changed lib test integration_test
flutter analyze --fatal-infos --fatal-warnings
flutter test
```

with an Android device or emulator connected, run `flutter test integration_test/season_test.dart -d <device-id>`. see the [Android QA notes](docs/android-qa.md) for device checks.

### publishing a release

from `main`, use PowerShell, Git and Node.js 20+ with push access to `origin`. configure Android signing once using the instructions below.

```powershell
pwsh ./release.ps1
```

the default is a patch release. the script fetches tags, checks that local `main` includes the remote branch, and shows any uncommitted files. confirming includes **all** tracked changes and unignored files. it updates the version and Android build number in `pubspec.yaml`, commits the changes and pushes the branch and its new annotated tag together.

| command | result |
| --- | --- |
| `pwsh ./release.ps1 -DryRun` | preview using local tags without editing files or pushing |
| `pwsh ./release.ps1 -Bump minor` | release the next minor version |
| `pwsh ./release.ps1 -Bump major` | release the next major version |
| `pwsh ./release.ps1 -Yes` | include pending changes without prompting |

if the app version is already ahead of the highest stable tag, the default uses that version. when updating it by hand, also increase the Android build number. in Windows PowerShell you can run `.\release.ps1` directly.

[Release Suar](https://github.com/aandrsta/suar/actions/workflows/release.yml) verifies the tag and commit, runs CI, builds a universal APK, signs it with the configured key, and verifies its signature. only then does it publish the APK and SHA-256 checksum with [automatically generated release notes](https://cli.github.com/manual/gh_release_create). a successful push starts the workflow. check Actions for the final result. if signing fails, fix the secrets and rerun the jobs for that tag while it is still at the tip of `main`.

ordinary branch pushes only run CI. the manual **Run workflow** option on an untagged `main` commit also accepts custom Markdown. it calculates the next version and passes it to Flutter without rewriting the branch.

#### one-time Android signing

**updating a distributed APK?** reuse its original keystore and alias to preserve [Android update compatibility](https://developer.android.com/studio/publish/app-signing). set these repository secrets under **Settings → Secrets and variables → Actions**.

| secret | value |
| --- | --- |
| `KEYSTORE_BASE64` | base64 of the original keystore, without line breaks |
| `KEYSTORE_PASSWORD` | keystore password |
| `KEY_ALIAS` | signing alias, defaults to `suar` |
| `KEY_PASSWORD` | private key password, defaults to the keystore password |

with the GitHub CLI authenticated, you can pipe the keystore directly to [gh secret set](https://cli.github.com/manual/gh_secret_set) and enter passwords at the hidden prompts. keep private keys outside the checkout.

```powershell
[Convert]::ToBase64String([IO.File]::ReadAllBytes((Resolve-Path ~/path/to/original.jks).Path)) | gh secret set KEYSTORE_BASE64
gh secret set KEYSTORE_PASSWORD
gh secret set KEY_ALIAS
gh secret set KEY_PASSWORD
```

**already have the Suar production key locally?** with the PKCS12 file at `~/.android/suar-release.p12` and its password at `~/.config/suar/keystore-password`, run `pwsh ./release.ps1 -UploadSigning` once after logging in with GitHub CLI. this verifies the private key under alias `suar` and uploads the two required secrets without creating a new key or publishing a release. the command stops if signing secrets already exist. keep both files private and back them up separately.

**starting with a new signing key?** install JDK 17 and GitHub CLI, run `gh auth login` with repository admin access, then run this once.

```powershell
pwsh ./release.ps1 -SetupSigning
```

after confirmation, this creates `~/.android/suar-release.p12` and uploads the two required secrets to `aandrsta/suar`. back up the keystore and password securely. this command only configures signing. future releases use the normal command and do not require the GitHub CLI locally.

## behind the pixels

the lighthouse, keeper, and ships are drawn in [Dart](lib/core/widgets/sea.dart) with Flutter's `CustomPainter`. Pixelify Sans, Chakra Petch, and JetBrains Mono ship with their [font licenses](assets/fonts/).

curious how a quest works? open [the first chapter](assets/campaign/01.json). the story, lab steps, troubleshooting hints, and quiz answers all live together. if you edit a quest, keep its ID stable so returning keepers don't lose their place.
