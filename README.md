<p align="center">
  <img src="https://user-images.githubusercontent.com/29093946/226750819-82d48dc1-7e4f-4477-9d75-0636ac16059b.gif"/>
</p>

<p align="center">
   <a href="/LICENSE"><img src="https://img.shields.io/badge/license-MIT-green.svg?style=flat" /></a>
</p>

# Beaverlist

An iOS app for testing text fields by hand. It holds about 160 tricky inputs and gets them into the app you're testing in one tap: copy from the list, or type them with the Beaverlist keyboard.

## What's in it

| Group | Examples |
|---|---|
| Characters | tab, line break, em space, bell and escape characters, right-to-left override, leading and trailing spaces |
| Languages | Arabic, Hebrew, Korean, Tamil, Chinese, Japanese, Greek, Russian |
| Security | SQL injection, path traversal, script tags, unclosed HTML |
| Formats | broken emails, phone numbers, dates, URLs, IP addresses, file names, JSON |
| Numbers and length | numbers too big for 64 bits, separators, currency, 255+ character names and paths |
| Unicode | 37 cases from [chars-testing](https://github.com/stavares843/chars-testing), with the expected result |
| Markdown | 35 cases from [markdown-testing](https://github.com/stavares843/markdown-testing), with the expected result |

Every input is stored with its real characters, so a tab is a tab and a right-to-left override is the actual U+202E. The list shows invisible characters (`⇥`, `↵`, `[U+202E]`) so you can see what you're about to paste, and copying never trims anything.

## Two ways to use it

- **Copy.** Open Beaverlist, search or pick a group, tap an input, then paste it in the app you're testing.
- **Keyboard.** Add the keyboard in Settings › General › Keyboard › Keyboards › Add New Keyboard › Beaverlist QA. In any text field, switch to it with the globe key and tap an input to type it directly. It doesn't need full access, so it can't send anything anywhere. iOS doesn't allow custom keyboards in password fields.

## Build

The Xcode project is generated from `project.yml`:

```
brew install xcodegen
xcodegen generate
open Beaverlist.xcodeproj
```

Run the `Beaverlist` scheme. It builds the app and the keyboard; `Cmd+U` runs the unit and UI tests.

## Adding inputs

Add an object to `Cases/inputs.json` with `group`, `title` and `value`, and optionally `expect`. Use JSON escapes for special characters (`\t`, `\n`, `‮`). To refresh the Unicode and Markdown cases from their repos, run `scripts/sync-cases.sh`.

## License

MIT
