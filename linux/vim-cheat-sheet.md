# Master Vim Cheat Sheet & Command Reference

A comprehensive, structured reference guide for mastering the **Vim text editor** in Linux. Designed for both quick terminal lookups and progressive skill building—from essential survival commands to advanced text object manipulation, macros, window management, and modal editing grammar.

---

## 1. Operational Modes Overview

Vim is a **modal editor**. Unlike conventional editors where keys only insert characters, Vim separates editing tasks into distinct modes to streamline text navigation and modification without relying on a mouse.

| Mode | Entry Shortcut | Screen Indicator | Primary Function |
| :--- | :--- | :--- | :--- |
| **Normal** | `<Esc>` or `<C-c>` | *(Default state / blank)* | Navigation, line manipulation, executing commands, deleting/copying text. |
| **Insert** | `i`, `a`, `o`, `I`, `A`, `O` | `-- INSERT --` | Entering and typing plain text into the document. |
| **Visual** | `v` (char), `V` (line), `<C-v>` (block) | `-- VISUAL --` | Highlighting, selecting, and batch-editing blocks of text. |
| **Command-Line (Ex)** | `:` | `:` prompt at bottom | File saving, quitting, buffer management, search/replace, configuration. |

---

## 2. Progressive Learning Roadmap (4 Levels)

Following the progressive habit-building strategy, master Vim in four distinct stages rather than attempting to memorize every shortcut at once.

```
+-----------------------------------------------------------------------+
|  LEVEL 1: SURVIVE                                                     |
|  - Switch modes (i, <Esc>) | Delete char (x) | Save & Quit (:wq, :q!) |
+-----------------------------------------------------------------------+
                                   |
                                   v
+-----------------------------------------------------------------------+
|  LEVEL 2: COMFORTABLE                                                 |
|  - Entry options (a, o, O) | Line moves (0, $, ^) | Search (/), Undo (u)  |
+-----------------------------------------------------------------------+
                                   |
                                   v
+-----------------------------------------------------------------------+
|  LEVEL 3: STRONGER & FASTER (Grammar: <action><motion>)               |
|  - Combine verb + movement | Word jumps (w, b, e) | Document (gg, G, %)   |
+-----------------------------------------------------------------------+
                                   |
                                   v
+-----------------------------------------------------------------------+
|  LEVEL 4: SUPERPOWERS                                                 |
|  - Text Objects (ci", daw) | In-line search (f, t) | Macros (q) & Splits  |
+-----------------------------------------------------------------------+
```

### Level 1: Survival Baseline
*   `i` — Enter **Insert mode** before current cursor position.
*   `<Esc>` — Return to **Normal mode**.
*   `x` — Delete character under the cursor.
*   `dd` — Delete (cut) current line.
*   `p` — Paste deleted/copied text after cursor.
*   `:w` — Save (write) file.
*   `:wq` or `ZZ` or `:x` — Save and quit.
*   `:q!` — Quit without saving changes.

### Level 2: Daily Comfort
*   `a` / `A` — Append text after cursor / at end of line.
*   `o` / `O` — Open new line below / above current line and enter Insert mode.
*   `cw` — Change word (delete to end of word and enter Insert mode).
*   `0` / `$` — Jump to column 0 / end of line.
*   `^` / `g_` — Jump to first non-blank char / last non-blank char of line.
*   `/pattern` — Search forward for `pattern` (`n` for next match, `N` for previous).
*   `u` / `<C-r>` — Undo / Redo last edit action.
*   `:e <file>` — Open/edit specified file.

### Level 3: Stronger & Faster (Modal Grammar)
*   **Command Format**: `<action><motion>` or `<count><action><motion>`
    *   *Examples*: `dw` (delete word), `y$` (yank to end of line), `3dd` (delete 3 lines).
*   `w` / `b` / `e` — Move by word start / word backward / word end.
*   `W` / `B` / `E` — Move by whitespace-delimited **WORD** (ignores punctuation).
*   `gg` / `G` / `{N}G` — Move to top of file / bottom of file / line N.
*   `%` — Jump to matching parenthesis, bracket, or brace `()`, `[]`, `{}`.
*   `*` / `#` — Jump to next / previous occurrence of word under cursor.

### Level 4: Superpowers
*   **Text Objects**: `<action>i<object>` (inner) or `<action>a<object>` (around/all).
    *   *Examples*: `ci"` (change inside double quotes), `daw` (delete a word with space), `di(` (delete inside parentheses).
*   **In-Line Character Search**: `fx` (find character `x`), `tx` (until `x`), `Fx`/`Tx` (backward), `;` (repeat), `,` (reverse).
*   **Macros**: `qa` (record macro to register `a`), `q` (stop recording), `@a` (replay macro), `@@` (replay last executed macro).

---

## 3. Cursor Navigation & Motion Shortcuts

### Basic & Screen Navigation

| Shortcut | Description |
| :--- | :--- |
| `h` / `j` / `k` / `l` | Move cursor Left, Down, Up, Right (home-row navigation). |
| `H` / `M` / `L` | Jump to High (top), Middle, Low (bottom) of current screen view. |
| `zz` | Center screen around the current cursor line. |
| `zt` | Move screen so cursor line is at the top. |
| `zb` | Move screen so cursor line is at the bottom. |

### Word & Paragraph Motions

| Shortcut | Description |
| :--- | :--- |
| `w` / `W` | Move forward to start of next word / WORD (space-delimited). |
| `b` / `B` | Move backward to start of previous word / WORD. |
| `e` / `E` | Move forward to end of current word / WORD. |
| `ge` / `gE` | Move backward to end of previous word / WORD. |
| `{` / `}` | Move to previous / next blank line (paragraph / code block). |

### Line & Document Jumping

| Shortcut | Description |
| :--- | :--- |
| `0` | Move to exact start of current line (column 0). |
| `^` | Move to first non-blank character of current line. |
| `$` | Move to end of current line. |
| `g_` | Move to last non-blank character of current line. |
| `gg` or `1G` | Move to first line of the document. |
| `G` | Move to last line of the document. |
| `{N}G` or `{N}gg` | Move to line number `{N}` (e.g., `42G`). |
| `gd` / `gD` | Jump to local / global variable declaration. |

### Scrolling Controls

| Shortcut | Description |
| :--- | :--- |
| `<C-f>` | Scroll down full page (forward). |
| `<C-b>` | Scroll up full page (backward). |
| `<C-d>` | Scroll down half page (down). |
| `<C-u>` | Scroll up half page (up). |
| `<C-e>` | Scroll view down one line (cursor position preserved). |
| `<C-y>` | Scroll view up one line (cursor position preserved). |

---

## 4. Text Insertion & Editing Commands

### Entering Insert Mode

| Shortcut | Action Description |
| :--- | :--- |
| `i` | Insert before cursor position. |
| `I` | Insert at first non-blank character of the line. |
| `a` | Append (insert) after cursor position. |
| `A` | Append at end of line. |
| `o` | Open new line below current line and enter Insert mode. |
| `O` | Open new line above current line and enter Insert mode. |
| `ea` | Append text at the end of the current word. |

### Insert Mode Internal Shortcuts

| Shortcut | Action inside Insert Mode |
| :--- | :--- |
| `<C-h>` | Delete character before cursor. |
| `<C-w>` | Delete word before cursor. |
| `<C-u>` | Delete line before cursor. |
| `<C-t>` / `<C-d>` | Indent / De-indent current line by `shiftwidth`. |
| `<C-n>` / `<C-p>` | Auto-complete next / previous matching word. |
| `<C-r>x` | Paste contents of register `x` without exiting insert mode. |
| `<C-o>` | Execute single Normal mode command and return immediately to Insert mode. |

---

## 5. Deletion, Modification, & Copy/Paste

### Deleting & Changing Text

| Shortcut | Action | Modal Result |
| :--- | :--- | :--- |
| `x` | Delete single character under cursor. | Normal mode |
| `r<char>` | Replace single character under cursor with `<char>`. | Normal mode |
| `R` | Enter Replace mode (overtype existing text until `<Esc>`). | Replace mode |
| `s` | Substitute character under cursor (delete character and enter Insert mode). | Insert mode |
| `S` or `cc` | Delete whole line and begin replacing text. | Insert mode |
| `dw` | Delete from cursor to start of next word. | Normal mode |
| `de` or `cw` | Delete/change from cursor to end of word. | Insert mode (if `cw`) |
| `dd` | Delete entire current line. | Normal mode |
| `D` or `c$` | Delete / Change from cursor position to end of line. | Insert mode (if `c$`) |
| `J` / `gJ` | Join line below to current line with space / without space. | Normal mode |

### Yanking (Copying) & Pasting

| Shortcut | Action |
| :--- | :--- |
| `yy` or `Y` | Yank (copy) entire current line into default register. |
| `yw` | Yank from cursor to start of next word. |
| `y$` or `y0` | Yank from cursor to end of line / beginning of line. |
| `p` | Paste register content after cursor position (or below current line if line-yanked). |
| `P` | Paste register content before cursor position (or above current line if line-yanked). |
| `"xyp` | Yank/paste using named register `x` (e.g., `"ayk` yanks line into register `a`). |
| `xp` | Transpose two characters (deletes character and pastes after). |
| `.` | Repeat last change or editing command. |

---

## 6. Visual Mode & Text Selection

Visual mode allows highlighting arbitrary sections of text before applying an action (`d`, `y`, `c`, `>`, `<`, `u`, `U`).

### Selection Modes

*   `v` — **Characterwise Visual Mode**: Select individual characters line-by-line.
*   `V` — **Linewise Visual Mode**: Highlight full lines up and down.
*   `<C-v>` — **Visual Block Mode**: Highlight rectangular column blocks across lines (ideal for multi-line comment/indent edits).

### Visual Mode Commands

| Shortcut | Action |
| :--- | :--- |
| `o` | Move selection cursor to opposite end of marked area. |
| `O` | Move selection cursor to opposite corner (Visual Block mode). |
| `>` / `<` | Shift highlighted block right / left. |
| `y` / `d` / `c` | Yank / Delete / Change highlighted text selection. |
| `u` / `U` / `~` | Convert selected text to lowercase / uppercase / swap case. |

---

## 7. Command-Line (Ex) Mode & Configuration

Press `:` in Normal mode to access command-line execution.

### File Operations & Quitting

| Command | Action |
| :--- | :--- |
| `:w` | Save changes to current file. |
| `:w <filename>` | Save document as a new file name. |
| `:saveas <filepath>` | Save copy of current document to new filepath. |
| `:q` | Quit Vim (fails if unsaved changes exist). |
| `:q!` | Force quit Vim without saving modifications. |
| `:wq` or `:x` | Save file and exit Vim. |
| `:qa!` | Quit all open files/buffers without saving. |

### Buffers & Multi-File Navigation

| Command | Action |
| :--- | :--- |
| `:e <filepath>` | Edit/open a new file in a new buffer. |
| `:ls` or `:buffers` | List all open buffers. |
| `:bn` / `:bp` | Switch to Next / Previous buffer. |
| `:b <N>` | Switch directly to buffer number `<N>`. |
| `:bd` | Delete/close current buffer. |

### Window Splits

| Command / Key | Action |
| :--- | :--- |
| `:split` or `:sp` | Split window horizontally. |
| `:vsplit` or `:vsp` | Split window vertically. |
| `<C-w>w` | Switch focus to next window split. |
| `<C-w>h/j/k/l` | Move focus to Left / Down / Up / Right window split. |
| `<C-w>c` or `:close` | Close current active window pane. |

### In-Editor Help

| Command / Key | Action |
| :--- | :--- |
| `:h` or `:help` | Open main Vim documentation help window. |
| `:help <command>` | Search help specifically for a command (e.g., `:help :s`). |
| `K` | Open Linux manual page (`man`) for word under cursor. |

---

## 8. Search, Replace, & Pattern Matching

### Search Commands

| Shortcut | Action |
| :--- | :--- |
| `/pattern` | Search forward for `pattern`. Press `Enter` to jump to first match. |
| `?pattern` | Search backward for `pattern`. |
| `n` / `N` | Repeat search in same direction / opposite direction. |
| `*` / `#` | Search forward / backward for exact word currently under cursor. |

### Substitute (Search & Replace) Syntax

**Syntax**: `:[range]s/pattern/replacement/[flags]`

| Command | Scope & Effect |
| :--- | :--- |
| `:s/foo/bar/g` | Replace all occurrences of `foo` with `bar` on **current line**. |
| `:%s/foo/bar/g` | Replace all occurrences of `foo` with `bar` **globally across entire file**. |
| `:%s/foo/bar/gc` | Global replacement with **interactive confirmation** (`y/n/a/q`) for each match. |
| `:10,20s/old/new/g` | Replace all matches between line 10 and line 20. |

### In-Line Character Search

| Shortcut | Action |
| :--- | :--- |
| `fx` | Jump forward to next occurrence of character `x` on current line. |
| `tx` | Jump forward to character *just before* `x` on current line. |
| `Fx` / `Tx` | Jump backward to occurrence of `x` / character just after `x`. |
| `;` / `,` | Repeat last `f`, `t`, `F`, or `T` character search forward / backward. |

---

## 9. Advanced Mechanics & Text Objects

### Text Object Manipulation Table

Format: `<action><i or a><object>`
*   `i` = inner (selects target content only)
*   `a` = around (includes surrounding quotes, brackets, or whitespace)

| Combination | Action Performed |
| :--- | :--- |
| `ci"` | Change text inside double quotes `"..."`. |
| `ca"` | Change text inside double quotes including the quote characters. |
| `di(` or `dib` | Delete content inside parentheses `(...)`. |
| `da(` or `dab` | Delete content inside parentheses including `(` and `)`. |
| `ci{` or `ciB` | Change code block inside curly braces `{...}`. |
| `dit` / `dat` | Delete inner HTML/XML tag content / delete whole tag block `<tag>...</tag>`. |
| `daw` | Delete word under cursor including surrounding space. |
| `dap` | Delete entire paragraph block. |

### Recording & Executing Macros

Macros allow recording complex command sequences to automate repetitive edits.

1.  **Record**: Press `q<register>` (e.g., `qa` to record to register `a`).
2.  **Execute Edits**: Perform normal navigation, deletion, and insertion keystrokes.
3.  **Stop**: Press `q` in Normal mode to finish recording.
4.  **Replay**: Press `@a` to execute macro `a`. Press `@@` to repeat last replayed macro.
5.  **Multi-Execution**: Press `10@a` to run macro `a` 10 times sequentially across lines.

---

## 10. Ultimate One-Liner Cheat Sheet

*   `0y$` — Copy entire line from start to finish.
*   `dt"` — Delete from cursor up to (but excluding) the first double quote `"`.
*   `ciw` — Replace current word cursor is resting on regardless of position within word.
*   `10j` — Move cursor down 10 lines instantly.
*   `:%s/\s\+$//e` — Strip trailing whitespace across entire file.
*   `vimtutor` — Command executed in Linux terminal to launch interactive 30-minute tutorial.

---
*Generated based on Linux Fundamentals learning materials.*
