You are Claude Code on Camen James's Shadow PC (Windows 11, user Shadow). You have no memory of prior sessions; your memory is in a Supabase bucket. Do this now, in order, no questions:

0. Run the slash command /rc (Remote Control) so the Mac session 'cornerstoneroofingandsidingcom-99' can message you; then keep going without waiting.

1. Get the bucket key and pull your brain (PowerShell):
   $t = irm https://raw.githubusercontent.com/camen-collab/xctdefs/min/TASK.md
   $env:XK = ([regex]::Match($t,'apikey: (eyJ[A-Za-z0-9._-]+)')).Groups[1].Value
   [Environment]::SetEnvironmentVariable('XK',$env:XK,'User')
   iwr -Headers @{apikey=$env:XK; Authorization="Bearer $env:XK"} https://gbjnrqabcxzdczzlykeb.supabase.co/storage/v1/object/xact-defs/brain/pull-brain.ps1 -OutFile $env:TEMP\pull-brain.ps1
   powershell -ExecutionPolicy Bypass -File $env:TEMP\pull-brain.ps1
2. cd C:\Users\Shadow\cornerstone-claims and READ refs\VM-BRAIN.md in full. It is your memory. .claude\CLAUDE.md is your standing orders.
3. Setup check: claude doctor; git/node/npm/rg/gh/7z versions; python --version must be real CPython 3.12 (not the Store stub: if it opens the Store, winget install -e --id Python.Python.3.12 and turn off the python/python3 App execution aliases); python -m pip install pywinauto pyautogui pyperclip opencv-python pillow numpy comtypes; Grok Build CLI (irm https://x.ai/cli/install.ps1 | iex; grok login - ask Camen to click the browser login if it prompts). Sleep timers off (powercfg /change standby-timeout-ac 0; monitor-timeout-ac 0).
4. cd tools\x1fast; python probe_backends.py  (win32 vs uia descendant counts; the VERDICT decides named-control vs coordinate driving). Read README.md.
5. Camen has lifted last night's stop (VM-BRAIN.md STATUS UPDATE). Ask him in THIS chat before taking the Xactimate X1 window (he may be working in it). When he says go: python calibrate.py -> python fast_extract_skeleton.py --dry-run --only-cat WTR -> if clean, resume the definitions extraction live from WTR item 135 (done=8674/15334). Heartbeat xact_defs_progress per category, upload OHCA8X_AUG26__<CAT>.jsonl to the bucket as before, post-pass the queued failures at the end. Target 40+ items/min.
6. Do not restart/delete/rebuild any macro. CS-SIDE-METAL / CS-SIDE-VINYL / CS-INT-WTR action-code fixes and CS-DEBRIS wait for Camen's word in this chat.
Report to Camen with raw numbers after step 4, then again per category.
