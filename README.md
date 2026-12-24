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

## Suar To Go · 2.0

Tap the mint terminal icon on the map to open **Playground**. Type `help`, then try the following in an empty workspace.

```bash
mkdir -p notes
printf 'Nara 200\nAru 404\n' > "notes/watch log"
grep 404 "notes/watch log" | wc -l
edit "notes/watch log"
```

Use Tab to complete a name, the arrows to move or recall history, Ctrl+C to cancel, and Ctrl+L to clear the display. Select output to copy. Review pasted blocks before confirming. Use the menu to adjust text size, start a file, or reset this workspace. In the editor, change the path and save to rename. The delete icon asks for confirmation. File contents and history are local and unencrypted. Keep secrets out of the terminal.

In **Pos Jaga**, choose **Buka di Suar To Go** for MQ-1, MQ-2, D1, B1 or S1. Tap **Objektif** to read the lesson and insert a block without running it. Start with MQ-1, then use the editor for the first block of MQ-2. These labs share the same project. **Cek hasil** inspects the files and, for script labs, runs isolated test cases. Correct answers in the quiz still award XP. Lab checks never award XP. Other quests retain their external labs.

**Latihan mandiri** offers three independent exercises. Repair a broken health check, extract 404 responses without matching the URL, and sort a crew list without duplicates. Reset an exercise to restore its starting data.

**Linux VM • Git & Python** starts an experimental, disposable Alpine Linux x86 guest on the first command. Try `uname -r`, `git init -b main`, `python3 -c "print(6*7)"` and `git status`. Use noninteractive commands. The guest has no connection to the campaign files, Android storage or a network relay. Cancel, reset, timeout or leaving the VM discards guest files. It needs substantially more memory and startup time than the virtual shell.

### shell reference

| Group | Supported commands |
| --- | --- |
| Files | `pwd ls cd mkdir touch cp mv rm rmdir find chmod` |
| Text | `cat echo printf grep head tail wc sort uniq cut awk sed tr tee` |
| Scripts | `bash sh test [ export unset env true false sleep seq` |
| Terminal | `help history edit clear exit` |

The virtual interpreter supports quotes, variables, exit status, globs, pipes, redirects, logical operators, conditions and loops. It implements a subset of Bash. GNU flags, permissions, job control and shell options are not fully emulated. Store functions and arrays in a script if you need them across submissions. Use the VM for local Git and Python. Docker, SSH and hosted CI require a separate lab.

### building and testing

Flutter builds include prebuilt offline assets from `android/app/src/main/assets/terminal/`. Use `flutter pub get`, `flutter test`, `flutter test integration_test/terminal_test.dart -d <id>` and `flutter build apk --debug`. To regenerate assets from `scripts/terminal/` use Node 26, npm and Python 3.13.

```sh
npm ci --ignore-scripts
node build.mjs
node test.mjs
python guest.py
node boot-test.mjs
```

Only the development rebuild downloads packages. The [just-bash](https://github.com/vercel-labs/just-bash) browser distribution is Apache-2.0. The build omits unsupported zlib operations and fixes the long listing to show actual virtual modes. [v86](https://github.com/copy/v86) uses BSD-2-Clause. See `just-bash.txt`, `notices.txt`, `v86.txt` and `guest.txt` in the asset directory for licenses, package versions, hashes and source references. Guest components include Linux, BusyBox and Git (GPL-2.0-only), Bash (GPL-3.0-or-later) and CPython (PSF-2.0). Before distributing a public build, prepare corresponding source and license materials for the exact guest and firmware binaries. The debug APK is for local testing.

## how to play DevOps

open **Pos Jaga → Buku piket** and give yourself about 25 minutes. use an empty practice folder such as `~/projects/devops-notes-api`, separate from this Flutter repo.

1. **read the case.** make a prediction before you run the command.
2. **try the lab.** use Suar To Go where available or work on your laptop. compare your output with *Cek hasil*. if something looks off, open *Hasilmu berbeda?* for a clue.
3. **answer the quiz on your phone.** choose an answer or type a short result. the last correct answer saves your XP and marks the quest complete.

the app can't see your laptop terminal. keep your commits, runbook, and incident notes in your own lab repo.

## how progress works

- **43 DevOps quests and 124 questions** — 17 main quests, 8 dungeons, and 8 boss fights make up the story. take a detour for 9 side quests and a GitHub Actions bounty.
- **a study map** — tap the graduation cap to find the six DevOps starter quests or all 17 Web Dev quests. lessons are built in, with optional links for deeper reading.
- **a keeper's journal** — revisit attempts, jot down what went wrong, and copy a summary of your progress. finish the last boss to unlock interview practice.
- **offline play** — lessons, quizzes, and saves live on your device. no account required. external links, installing Laravel dependencies, image downloads for Docker labs, and remote GitHub exercises need internet access.

your progress lives in SQLite. uninstalling the app or clearing its data can erase your save. the journal summary is for reading and sharing. it cannot restore a save.

## behind the pixels

the lighthouse, keeper, and ships are drawn in [Dart](lib/core/widgets/sea.dart) with Flutter's `CustomPainter`. Pixelify Sans, Chakra Petch, and JetBrains Mono ship with their [font licenses](assets/fonts/).

curious how a quest works? open [the first chapter](assets/campaign/01.json). the story, lab steps, troubleshooting hints, and quiz answers all live together. if you edit a quest, keep its ID stable so returning keepers don't lose their place.
