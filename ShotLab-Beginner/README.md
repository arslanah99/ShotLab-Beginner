# ShotLab Beginner

**Why did a three-pointer score eight?**

At 11 seconds, a three-pointer adds three points. At 9 seconds, the same button adds eight. What do you think happens at exactly 10 seconds?

ShotLab is a small basketball scoreboard with a deliberate scoring bug. Build it, follow the compiled program in Ghidra, then see if a local AI model can find the same rule. You’ll rebuild the app with one corrected C function and test every shot at every second.

## Start here

1. On GitHub, choose **Code → Download ZIP** and extract the archive.
2. If the folder is called `ShotLab-Beginner-main`, rename it to `ShotLab-Beginner` and put it in **Downloads**.
3. Open **[Start-Here.html](Start-Here.html)** from Finder. The local guide walks you through installation and includes commands you can copy. The [text guide](START-HERE.txt) is readable right here on GitHub.

**Want to try the bug first?** Open `ShotLab-Preview.html` in your browser. Leave the clock paused. Click **Reset → 11s → 3 PTS**, then **9s → 3 PTS**. Watch **Last shot**. The team total adds both shots together.

## Build the app

The tutorial uses an **Apple silicon Mac with macOS 15 or newer**. The preview works without a compiler. For the reverse engineering exercise, build the executable on your Mac.

Open Terminal and run these lines one at a time.

```bash
cd "$HOME/Downloads/ShotLab-Beginner"
bash check.command
```

The check lists what’s installed. You can build as soon as the Apple C compiler is available. If it’s missing, run `xcode-select --install` and finish the installer first.

```bash
bash build.command
```

Try the same shots in **ShotLab Original**. Make your prediction for 10 seconds before you try it.

> If you want to solve the puzzle yourself, leave the `source/` folder closed until you’ve made your prediction. The source is included so you can build the app and check your work later.

## Follow the investigation

| Tool | What it does in this project |
| --- | --- |
| [Ghidra](https://github.com/NationalSecurityAgency/ghidra) | Turns compiled instructions into assembly and C-like pseudocode you can inspect. |
| [REA](https://github.com/morluto/rea) | Reverse Engineer Anything lets OpenCode request Ghidra’s analysis through the Model Context Protocol (MCP). |
| [Unsloth](https://unsloth.ai/download) | Runs the language model on your Mac. The recording uses Qwen 4 35B. Choose a model that fits your memory and passes the tool check. |
| [OpenCode](https://opencode.ai/) | Takes your prompt, requests tools and shows the model’s proposed fix. |

### Inspect it yourself

Follow steps **1–5** in the local guide, including the Ghidra and Java setup. From the project folder, run `bash inspect.command`. Finder opens a temporary folder containing a copy of the executable named `shot`.

1. Make a non-shared Ghidra project in Documents. Drag `shot` into it and accept the detected Mach-O format.
2. Double-click `shot`, choose **Yes** to analyze it, then **Analyze**.
3. In **Symbol Tree → Functions**, look for `entry` or `main`. Find the line that prints the shot result and follow the call to `award` or `_award` in the Decompiler.

If you’re doing the whole exercise by hand, jump to steps **11–12** of the guide. You can skip the AI setup.

### Ask the local model

Follow steps **6–10** of the guide to install the AI tools. Leave Unsloth open with the model loaded. Run the tool check first.

```bash
unsloth start doctor opencode --check-tools
```

Quit OpenCode before first-time registration. Run `bash setup-rea.command` and review the proposed changes to your OpenCode settings. If you already registered REA, use `bash setup-rea.command --check`.

1. Run `bash connect.command` from the ShotLab folder. Wait for **rea connected**. If the script offers `local`, review the prompt before approving temporary registration.
2. Type `copy` when prompted, then `go`. In OpenCode, check `/models` and `/mcps`, then paste the copied [analysis prompt](Prompt.txt). The script fills in the path to your compiled copy.
3. Compare the model’s prediction with your result. The three numbers in the diagnosis describe the bug.
4. In the **same OpenCode chat**, select **Build** and paste [Fix.txt](Fix.txt). Review the change and approve only the creation of `fixed.c` beside `shot`.

Keep approval prompts enabled. The temporary folder separates the executable from the source, but the agent can still request access to other files. Use the included demo and decline unrelated requests.

## Rebuild and test

Open a new Terminal tab and return to the project folder.

```bash
cd "$HOME/Downloads/ShotLab-Beginner"
bash rebuild.command
```

A linked session reads `fixed.c` automatically. **To paste the function by hand as shown in the video**, run `bash rebuild.command --paste` instead. Paste only the C function, including its closing brace. Review the proposal, type `build` and press Return.

The script keeps the original app and builds a second one in `out/Rebuilt/`. It checks three shot values at each clock setting from 0 to 720 seconds.

<details>
<summary>Finished? Check your results</summary>

| Three-pointer | Original | Rebuilt |
| --- | ---: | ---: |
| 11 seconds | +3 | +3 |
| 10 seconds | +8 | +3 |
| 9 seconds | +8 | +3 |

A successful rebuild scores **2,163 out of 2,163** correctly. It fixes 11 cases and leaves 2,152 unchanged.

In both windows, click **Reset → 10s → 3 PTS**. Compare **Last shot**. You can also read the full result in `out/Rebuilt/comparison.txt`.

</details>

---

The bundled typefaces are Barlow Condensed, DM Mono and DM Sans. Their license files are in [licenses/](licenses/).
