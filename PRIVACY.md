**English** | [Українська](PRIVACY.uk.md) | [Русский](PRIVACY.ru.md)

# Privacy policy

2026-12-22

restic-rclone is a container image with the open-source programs restic and rclone. Its owner runs it to back up their own
data to storage they choose themselves, Google Drive included.

- **Google user data.** With the owner's consent the program uses the Google Drive scope `drive.file`: it sees only the
  files it created itself, no other content of the Drive. It uses this access only to write, read, check and delete the
  encrypted files of the backup.
- **Storage.** The backup is encrypted by restic before the upload. The access token and the keys are kept only by the
  owner, on the owner's own systems.
- **Sharing.** Nothing is collected by or sent to the authors of this image, sold, passed to third parties or used for
  advertising or for training models. There is no telemetry.
- **Deletion.** The owner deletes the backup folder in Google Drive and withdraws the access at
  https://myaccount.google.com/connections.

Questions: https://github.com/extoor/restic-rclone/issues
