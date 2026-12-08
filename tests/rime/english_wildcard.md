# English wildcard search in Wanxiang Pro

The local extension is `Rime/lua/english_wildcard.lua`. The user patch in `Rime/wanxiang_pro.custom.yaml` loads it. Vendor Lua files are unchanged.

## Use

1. Stay in Chinese mode, with English candidates enabled.
2. Type a pattern that starts with an English letter, such as `h?l?o`.
3. Select the English candidate by number. Space selects the first candidate.

| Pattern | Matching example |
| --- | --- |
| `h*o` | `hello` |
| `he*llo` | `hello`, because `*` can match zero characters |
| `h*l*o` | `hello` |
| `h**o` | `hello` |
| `h?llo` | `hello` |
| `h?l?o` | `hello` |
| `h???o` | `hello` |
| `h*?o` | `hello` |
| `h??o` | `hero`, but not `hello` |

`*` matches zero or more characters. `?` matches exactly one character. Repeated and mixed wildcards are supported. The pattern must match the complete dictionary entry. English letter matching ignores case.

Use lowercase patterns. Uppercase `V` remains the calculator prefix. Leading wildcards are not supported, so use `a*tion`, not `*tion`.

The extension searches the installed `dicts/en.dict.yaml` word list. It does not search learned entries in the English UserDB. Results use the dictionary weights. There is no extra result-count cutoff.

A question mark after an unfinished word is now a wildcard. Commit the word first if you want ordinary question-mark punctuation. Standalone punctuation and direct ASCII mode remain unchanged.

After moving the caret inside a pattern, move it back to the end before selecting the complete word. Rime otherwise shows candidates for the segment before the caret.

## Tests

From the dotfiles repository:

```sh
lua tests/rime/test_english_wildcard.lua Rime/lua
luac -p Rime/lua/english_wildcard.lua
git diff --check
```

Native integration tests also ran with Squirrel's installed librime and plugins in an isolated configuration. They covered wildcard selection, repeated and mixed wildcards, exact-length exclusions, normal Chinese and English input, keypad multiplication, and editing followed by End. Calculator and Unicode input were also checked. Test execution did not use the live personal dictionaries.
