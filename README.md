# docDB

## Description
![docDB](assets/images/docDB.png)

Manage documents versions with simple shared folder database.

- Shared folder for SQLite database and document versions.
- Users authentication via SQLite db.
- Documents tags, search and sorting, filter by tags.
- Manage document events, with graph representation.

## Installation

Tested on Flutter 3.29.3.

To build on windows:  
```
flutter pub get
flutter build windows
```
## Getting started

- Fill config file.
- Copy dbs dir to your binary folder.
- Add users to table "employee" with PasswordHash "0".

- First login with user name will hash user password.To reset password, admin must set PasswordHash column to "0" again.

![Login](assets/images/login.jpg)

- Add document via drag'n'drop.Create first version. Add tag with [tagsname] before document name.

![document](assets/images/document.jpg)

- Create document events and dependencies via events page.

![events](assets/images/events.jpg)








