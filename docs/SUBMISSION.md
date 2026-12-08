# Submission checklist (applicant)

The project is complete locally, with git history committed milestone by
milestone. These steps need your own accounts, so they have **not** been done
for you.

## 1. Publish the public GitHub repository

```bash
cd 021-trading-app-flutter
gh repo create 021-trading-app-flutter --public --source=. --remote=origin --push
# or, without the GitHub CLI: create an empty public repo on github.com, then
git remote add origin https://github.com/<your-username>/021-trading-app-flutter.git
git push -u origin main
```

Then:

- [ ] Open the repository in a logged-out/private browser window to confirm
      it is public.
- [ ] Clone it into a clean folder and run `flutter pub get && flutter test
      && flutter run`.
- [ ] Check that no personal files, signing keys or secrets were committed
      (`git ls-files` should list only source, tests, docs and platform
      scaffolding; `build/` and `.dart_tool/` are ignored).

## 2. Optional: more screenshots

`docs/screenshots/market.png` is a real simulator capture. To add more
(Watchlists, Ticket, Portfolio, Orders), run the app, then:

```bash
xcrun simctl io booted screenshot docs/screenshots/<name>.png   # iOS simulator
adb exec-out screencap -p > docs/screenshots/<name>.png          # Android emulator
```

Reference them in `README.md` under the first screenshot.

## 3. Record the walkthrough (3–5 minutes)

1. Launch the app and point out the **SIMULATED DATA** badge.
2. **Market:** the ten symbols and the green/red flashes.
3. **Stress mode:** speedometer icon → *Stress*. Show the banner and
   ~100 updates/s, then scroll to show it stays smooth. Set it back to *Normal*.
4. **Watchlists:** create one and rename it, add stocks (and show the
   duplicate message), drag to reorder, swipe to remove (and Undo). Put TCS
   in two lists and show the same LTP in both.
5. **Ticket:** open it from a watchlist row and show the live LTP and
   estimate. Enter `1.5` (inline error) and then a huge quantity
   (insufficient balance). Place a valid **Buy**.
6. **Confirmation**, then **Portfolio:** the new holding with live P&L.
   Change the sort.
7. **Sell:** tap the holding and do a partial Sell, then a full Sell. Show
   the wallet update and the row disappearing.
8. **Orders:** the persisted history.
9. **Restart:** swipe the app away, reopen it, and show the watchlists,
   wallet, holdings and orders restored.

Upload it (YouTube unlisted, Loom, Drive) and include the link in your
submission.

## 4. Submit before Friday, 11 December 2026

Include the public repo URL and the video link.
