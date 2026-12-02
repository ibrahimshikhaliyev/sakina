# Publishing the Android app

Sakina for Android is published in three free stores:

| Store | Who builds and signs the APK | Updates |
|---|---|---|
| **F-Droid** | F-Droid builds it from this repo and signs it with **its own key** | Automatic: it notices each new `v…` tag |
| **Huawei AppGallery** | You, with `android/build-release.sh` and **your release key** | You upload each version |
| **Samsung Galaxy Store** | You, with the same script and the same key | You upload each version |

Because F-Droid signs with its own key, a phone can't switch between the F-Droid version and the
AppGallery/Galaxy Store version (or the old `ZikrReminder.apk`) without uninstalling first, which deletes the
counts. Export the zikr list before switching.

Everything the stores ask for is in this repo:

| What | Where |
|---|---|
| Name, short and full description, "what's new", in English, Russian, Azerbaijani, Turkish | `fastlane/metadata/android/<language>/` |
| Screenshots | `fastlane/metadata/android/en-US/images/phoneScreenshots/` |
| Icon with rounded corners (F-Droid) | `fastlane/metadata/android/en-US/images/icon.png` |
| Square icons (AppGallery 216 px, Galaxy Store 512 px) | `docs/store/icon-216.png`, `docs/store/icon-512.png` |
| Privacy policy | `PRIVACY.md`, link: https://github.com/ibrahimshikhaliyev/sakina/blob/main/PRIVACY.md |
| License | `LICENSE` (GPL-3.0) |

---

## Once, before the first release

### 1. Make the repo public, with the Android app on `main`

- F-Droid only builds public code: GitHub → the repo → **Settings → General → Danger Zone → Change visibility →
  Public**.
- The store descriptions and the privacy policy link to files on `main`, so merge the branch with the latest
  Android work into `main` first.

### 2. Create your release key

This key signs every APK you upload to AppGallery and Galaxy Store. **If you lose it or its password, you can never
update the app there again**; you'd have to publish a new app. Run once, in Terminal:

```bash
cd ~/Desktop/Personal_projects/zikr-reminder/android
/opt/homebrew/opt/openjdk@21/bin/keytool -genkeypair -v -keystore sakina-release.jks -alias sakina \
    -keyalg RSA -keysize 4096 -validity 10000 -dname "CN=Sakina"
```

It asks for a password twice. Then create `android/keystore.properties` with that password:

```properties
storeFile=sakina-release.jks
storePassword=YOUR-PASSWORD
keyAlias=sakina
keyPassword=YOUR-PASSWORD
```

git ignores both files, so they never reach GitHub. **Back up both** (the `.jks` file and the password) somewhere
safe outside this folder, for example a password manager.

---

## Every release

1. **Raise the version** in `android/app/build.gradle.kts`: `versionCode` by one (7 → 8 …) and `versionName`
   (3.0 → 3.1 …).
2. **Write what's new**, at most 500 characters, in all four languages:
   `fastlane/metadata/android/{en-US,ru-RU,az-AZ,tr-TR}/changelogs/<versionCode>.txt`.
3. **Commit, tag and push** (the tag is `v` + `versionName`):
   ```bash
   git commit -am "Android 3.1" && git tag v3.1 && git push && git push --tags
   ```
   F-Droid picks up the tag by itself within a few days, after its first inclusion (below).
4. **Build the APK** for AppGallery and Galaxy Store:
   ```bash
   cd android && ./build-release.sh     # → android/Sakina-3.1.apk
   ```
5. **Upload** `Sakina-<version>.apk` in AppGallery Connect and the Samsung Seller Portal (sections below), paste
   the "what's new" text, and submit for review.

---

## F-Droid

F-Droid is a free store of open-source apps. It builds the app itself from the `v…` tags in this repo, using the
build recipe below. Review for a new app usually takes a few weeks.

### First submission

1. Create a free account on **gitlab.com**.
2. Open **https://gitlab.com/fdroid/fdroiddata** and press **Fork**. Keep the fork **public**.
3. In your fork, on a **new branch** (not `master`), add the file `metadata/app.zikrreminder.yml` with the recipe
   below. GitLab's web editor is enough: **+ → New file**.
4. Open a **merge request** from that branch to `fdroid/fdroiddata` `master`, titled **New app: Sakina**. Its
   description template asks what the app does, why you wrote it, and a checklist; tick what applies and explain
   the rest.
5. F-Droid's pipeline builds the app automatically. If GitLab asks for a phone number or credit card to run it, don't
   give one: leave a note in the merge request and the reviewers start it. Reviewers may ask questions in the
   merge request; answer them there until it's merged.

Slower alternative without writing the recipe yourself: open an issue at **https://gitlab.com/fdroid/rfp**
("Request For Packaging") with the repo link, and a volunteer packages it.

### The recipe (`metadata/app.zikrreminder.yml`)

```yaml
Categories:
  - Religion
License: GPL-3.0-only
AuthorName: Ibrahim Shikhaliyev
SourceCode: https://github.com/ibrahimshikhaliyev/sakina
IssueTracker: https://github.com/ibrahimshikhaliyev/sakina/issues

AutoName: Sakina

RepoType: git
Repo: https://github.com/ibrahimshikhaliyev/sakina.git

Builds:
  - versionName: '3.0'
    versionCode: 7
    commit: 183bdbb2911be97ade8cdc1fddf88342c7a9b248
    subdir: android/app
    gradle:
      - yes

AutoUpdateMode: Version
UpdateCheckMode: Tags
CurrentVersion: '3.0'
CurrentVersionCode: 7
```

- `commit` is the full hash of the `v3.0` commit: F-Droid doesn't accept tag names there.
- F-Droid signs the app with **its own key** (decided on 2026-12-02; it can't be switched to your key later without
  breaking updates for F-Droid users).
- After the first inclusion, F-Droid's bot adds each new `v…` tag to the recipe by itself; you don't edit it again.
- F-Droid reads the name, descriptions, icon, screenshots and changelogs from `fastlane/metadata/android/`, so the
  recipe doesn't repeat them.
- Checked locally with F-Droid's own tools (`fdroid lint`, `rewritemeta`, `checkupdates`, `scanner`: 0 problems),
  and their cleaned copy of the source builds. F-Droid builds with its own Gradle, which must be listed in
  [gradle-transparency-log](https://gitlab.com/fdroid/gradle-transparency-log); 9.9.2 is. Check it there before
  moving to a newer Gradle.

### Questions reviewers may ask

- **Texts' licenses**: the Qur'an translations shown in the app (Sahih International, Kuliev,
  Məmmədəliyev–Bünyadov, Diyanet) are short quotes from copyrighted works. Reviewers may label the app
  *NonFreeAssets*; the app is still listed, with that note.
- **Permissions**: F-Droid lists them on the app's page; nothing to do.

---

## Huawei AppGallery

1. **Account** (free): sign up at **developer.huawei.com**, then complete identity verification as an individual
   (ID document; it can take a few days).
2. **AppGallery Connect → My apps → New app**: Android, package name `app.zikrreminder`, default language.
3. **App information**:
   - name, brief introduction (`short_description.txt`), introduction (`full_description.txt`) per language;
   - icon `docs/store/icon-216.png`, screenshots from `phoneScreenshots/`;
   - category **Lifestyle**, privacy policy link (above);
   - countries: everywhere except mainland China, which needs extra Chinese licences.
4. **Version information**: upload `android/Sakina-<version>.apk`, answer the content rating questions (no
   violence, no user-generated content, no data collected), price **Free**.
5. **Submit for review**. If a permission is questioned, `PRIVACY.md` explains each one.

## Samsung Galaxy Store

1. **Account** (free): sign up at **seller.samsungapps.com** with a Samsung account and choose
   **private seller** (free apps only).
2. **Add New Application → Android**: default language and app name.
3. **Binary**: upload `android/Sakina-<version>.apk`; keep all devices selected.
4. **App information**:
   - descriptions per language (add Russian, Azerbaijani, Turkish as extra languages);
   - icon `docs/store/icon-512.png`, screenshots from `phoneScreenshots/`;
   - category **Lifestyle**, age rating questionnaire, privacy policy link;
   - a support e-mail: shown publicly, so use an address you don't mind sharing.
5. **Countries/regions**: all. **Price**: free. **Submit**; review usually takes a few days.
