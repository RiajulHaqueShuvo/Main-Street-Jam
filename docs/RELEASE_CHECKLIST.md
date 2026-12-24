# Release checklist

## Before the first upload

- [ ] The phone list in `QA_REPORT.md` passes on at least two phones
- [ ] The trademark check for the name is finished
- [ ] The package ID `com.mainstreetjam.puzzle` is final. **It can never change after the first upload**
- [ ] Google Play developer account ($25, identity check)
- [ ] Privacy policy on a public web page
- [ ] Release key created by the owner. Two private backups. Never in Git, never in a chat
- [ ] Release AAB: needs Godot's Android build template and the Gradle tools

## Store page

- [ ] Title, short and full description in American English
- [ ] Icon 512 x 512 (`assets/ui/icon.png`), feature graphic 1024 x 500, at least 4 phone screenshots
- [ ] Content rating, target audience 13 and over, data safety form (no data collected), ads: no

## Closed test

- [ ] 15-20 testers invited. At least 12 must stay opted in for 14 days in a row
- [ ] Ask testers where they got stuck, and which levels felt too easy or too hard

## Launch

- [ ] Apply for production access
- [ ] Raise `version/code` for every upload
