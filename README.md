<div align="center">

<img src="web/icons/Icon-192.png" width="72" alt="Sprint Poker logo">

# Sprint Poker

**Planning poker for agile teams. Share a link, pick a card, reveal together.**

[Open the app](https://sprint-poker.onrender.com) · [Watch the demo (MP4)](docs/demo.mp4) · [Server repository](https://github.com/namosarawut/sprint-poker-manager)

![Flutter 3.27](https://img.shields.io/badge/Flutter-3.27-02569B?logo=flutter&logoColor=white)
![Socket.IO](https://img.shields.io/badge/Socket.IO-realtime-010101?logo=socketdotio&logoColor=white)
![Hosted on Render](https://img.shields.io/badge/Hosted_on-Render-46E3B7?logo=render&logoColor=black)

<img src="docs/demo.gif" width="900" alt="Six people vote, throw things at each other, reveal their cards, then agree on the next issue">

</div>

## Features

- **No sign-up.** Create a room, send the invite link, and the team joins with a name and an avatar.
- **Hidden votes.** The server keeps every vote to itself until the host reveals the cards.
- **A summary that starts the discussion.** See the average and the spread, with the highest and lowest cards highlighted.
- **A queue of issues.** Paste your issue links once and move through them round by round.
- **Rejoin where you left off.** Refresh the page or lose the connection, and you return to the same seat with the same vote.
- **A bit of fun.** Throw paper, hearts or tomatoes, nudge whoever hasn't voted, win the "fastest" and "closest" awards, and get confetti when everyone agrees.
- **Works on phones, tablets and desktops.** Animations respect the reduced motion setting.

## Screenshots

| Create a room | Reveal the cards |
|---|---|
| ![Form for creating a room](docs/create-room.png) | ![Average, vote spread, awards, and the highest and lowest cards highlighted](docs/reveal.png) |
| **Throw something at a teammate** | **Everyone agrees** |
| ![Menu with paper, heart and tomato](docs/throw-menu.png) | ![Confetti over a unanimous vote](docs/unanimous.png) |

<img src="docs/mobile.png" width="900" alt="Voting, the reveal and a unanimous round on a phone">

## How a round works

1. The host creates a room, adds issue links if there are any, and shares the invite link.
2. Everyone picks a card: 1, 2, 3, 5, 8 or coffee. You can change your card until the reveal.
3. The host reveals the cards. The highest and lowest voters explain their thinking first.
4. The host moves on to the next issue, or runs another vote on the last one.

## Architecture

```mermaid
flowchart LR
  A[Browser<br/>Flutter web] <-->|Socket.IO| B[Node.js server<br/>rooms in memory]
  C[Browser<br/>Flutter web] <-->|Socket.IO| B
```

| Part | Built with | Repository |
|---|---|---|
| Web app | Flutter, flutter_bloc, socket_io_client | this one |
| Server | Node.js, Express, Socket.IO | [sprint-poker-manager](https://github.com/namosarawut/sprint-poker-manager) |

The server's README lists every message the two sides exchange.

## Run it locally

You need [Flutter](https://docs.flutter.dev/get-started/install) 3.27.3, Node.js 22 and Chrome.

Start the server:

```bash
git clone https://github.com/namosarawut/sprint-poker-manager.git
cd sprint-poker-manager
npm install
npm run dev
```

In another terminal, start the web app:

```bash
git clone https://github.com/namosarawut/sprint-poker.git
cd sprint-poker
flutter pub get
flutter run -d chrome --dart-define=API_URL=http://localhost:10000
```

Without `API_URL`, the app connects to the live server.

## Tests

```bash
flutter analyze
flutter test
```

## Deploy

Render serves the committed `build/web` folder and deploys every push to `master`. Rebuild before you push a change to the app:

```bash
flutter build web --release
git add -f build/web
```

When a change needs both sides, deploy the server first.

## Project structure

```
lib/
  blocs/         room state and the server connection
  config/        theme and server address
  hlepers/       input checks and browser storage
  model/         rooms, votes and issues
  presentation/  screens and widgets
  routes/        page routes
test/            unit and widget tests
docs/            images and clips for this README
```

## Good to know

- Rooms live in the server's memory, so a server restart or deploy ends them.
- The live server runs on a free plan and sleeps after 15 minutes without visitors. The first visit after that can take about a minute to connect.
- A room holds up to 50 people. Names use up to 8 English letters.
