# The terminal take (part 4 of the video), recorded by VHS in one run.
#
#   cd ~/Desktop/INFO7375/lost_and_found && vhs submission/video/terminal-take.tape
#
# The same six commands as terminal-take.md, run for real on this checkout
# (main at ab824a5, the commit Azure runs). VHS types each command and
# records the whole run as one continuous video: nothing is cut or sped up.
# The hidden part at the top only does what you would do before pressing
# record: go to the repository and clear the screen. The pauses leave room
# for the spoken lines in terminal-take.md.

Output submission/video/out/terminal-take.mp4

Require dart
Require gitleaks

Set Shell bash
Set Width 1920
Set Height 1080
Set FontSize 24
Set LineHeight 1.25
Set Padding 36
Set Framerate 30
Set Theme "Catppuccin Mocha"
Set TypingSpeed 30ms
Set WaitTimeout 180s
Set WaitPattern /\$\s*$/

Hide
Type "cd ~/Desktop/INFO7375/lost_and_found && export PS1='\W $ ' && clear"
Enter
Sleep 1s
Show

# "One take. No key, no database, and no network except the hosted check."
Sleep 4s
Type "scripts/verify.sh --quick"
Enter
Wait
Sleep 3s

Type `scripts/check_hosted.sh https://findmystuff-web.icystone-e2255760.northcentralus.azurecontainerapps.io --commit "$(git rev-parse HEAD)"`
Enter
Wait
Sleep 5s

Type "cd lost_and_found_server && dart run bin/eval_grade.dart --replay eval/recordings/impostor.json test/fixtures/impostor_cases.json"
Enter
Wait
Sleep 7s

Type "dart run bin/eval_claims.dart --replay eval/recordings/claims.json"
Enter
Wait
Sleep 9s

Type "sed 's/a sticker on the top flap/a sticker on the top flap!/' test/fixtures/grade_cases.json > /tmp/changed_cases.json"
Enter
Wait
Type "dart run bin/eval_grade.dart --replay eval/recordings/grade.json /tmp/changed_cases.json"
Enter
Wait
Sleep 6s

Type "cd .. && tail -n 4 RUN_LOG.md"
Enter
Wait
Sleep 5s
