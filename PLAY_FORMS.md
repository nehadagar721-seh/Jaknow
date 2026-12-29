# JaKnow: Play Console forms (step 6d)

Play Console → your app → **Policy and programs → App content**. Fill in
each form below. The answers match the Privacy Policy
(`lib/data/legal.dart`); if the app starts collecting something new, change
both.

---

## 1. Privacy policy

    https://nehadagar721-seh.github.io/jaknow/privacy/

## 2. App access

Choose **"All or some functionality is restricted"** (you need an account).
Google's reviewers need a login, so **make a test account** in the app first:

1. On your phone, log out, then **Sign up** with a made-up mobile number
   that isn't yours (for example `9000012345`) and any 6-digit password.
   Pick a class and level.
2. In the form, tap **Add instructions**:
   - Name: `Test account`
   - Username: the mobile number you used
   - Password: the 6-digit password (type it into the Play Console only,
     never in chat)
   - Any other information: `Tap "Log in" on the first screen and enter
     the mobile number and 6-digit password.`

Keep this account. Don't delete it, or the review fails.

## 3. Ads

**No, my app does not contain ads.**

## 4. Content rating (IARC questionnaire)

- Email: your support email
- Category: **Reference, News, or Educational**
- Violence, blood, fear: **No** to everything
- Sexuality, nudity: **No**
- Bad language: **No**
- Drugs, alcohol, tobacco: **No**
- Gambling (real or simulated): **No**
- Do users interact or share content with each other? **Yes.** People see
  names on leaderboards and can make groups with a name; there is no
  chat between users.
- Does the app share the user's location with others? **No**
- Can users buy digital goods? **No**
- Unrestricted internet or web browser? **No** (news links open the
  phone's own browser)
- Is this a mainly news app? **No**

Expected result: **Everyone / PEGI 3 / IARC 3+**, with "Users Interact".

## 5. Target audience and content

See the note at the end of this file before you choose.

- Target age groups (recommended): **13–15, 16–17, 18 and over**
- "Could your app unintentionally appeal to children?" **Yes**, then
  explain: `JaKnow is a general knowledge app for students (school
  classes 5–12), exam takers and adults. It has no ads and no purchases.
  Users under 18 are asked to use it with a parent's or guardian's
  permission.`
- Store listing shown to children? Leave as Google decides.

## 6. News app

**No.** JaKnow is an education app that has a news section. It is not
mainly a news app.

## 7. Government app, financial features, health

- Government app: **No**
- Financial features: **None**
- Health apps: **No**

## 8. Data safety

### Overview
- Does your app collect or share any of the required user data types? **Yes**
- Is all of the user data encrypted in transit? **Yes**
- Which account creation methods? **Username and password** + **OAuth**
  (Google)
- Delete account URL:
  `https://nehadagar721-seh.github.io/jaknow/delete-account/`
- Can users ask for some data to be deleted without deleting the
  account? **No**

### Shared
**Nothing is "shared".** Supabase, Groq and Google Gemini only work for
JaKnow ("service providers"), and Google doesn't count that as sharing.

### Collected
For each one, tick **Collected**, **Not shared**, and **processed
ephemerally: No**. Required or optional, and why:

| Section | Data type | Required? | Why (tick these) |
|---|---|---|---|
| Personal info | **Name** | Required | App functionality, Account management |
| Personal info | **Email address** | Optional (Google sign-in only) | Account management |
| Personal info | **Phone number** | Required | Account management |
| Personal info | **Other info** (short bio) | Optional | App functionality |
| Photos and videos | **Photos** (profile photo) | Optional | App functionality |
| App activity | **App interactions** (quiz scores, XP, streak, lessons, saved items, groups) | Required | App functionality |
| App activity | **Other user-generated content** (questions to Boojho, group names) | Optional | App functionality |

**Don't tick** any of these (JaKnow doesn't collect them):
- Location, contacts, calendar, SMS, files
- Audio: the microphone uses the phone's own speech recognition, and the
  app doesn't keep any voice
- Health, financial info
- Web history
- Device or other IDs
- Crash logs and diagnostics

---

## Note: who is the app for (target age)

Google has extra rules (the **Families policy**) for apps that choose any
age group **under 13**:
- every outside service must be one Google approves for children
- AI features must follow extra rules for children
- reviews take longer, and the app can be refused

Boojho's AI chat sends questions to Groq and Gemini, which aren't on
Google's list for children.

**Recommended for the first launch:** 13 and over. Say **Yes** to "could
appeal to children" with the explanation above. This is honest, because
the app is for everyone, and it avoids the Families policy.

The risk: Class 5–7 lessons are for children aged about 10–12, and Boojho
is a cartoon. Google may still decide the app is for children and ask for
changes. If that happens, the fix is to turn off the AI chat for young
classes, or to move to the Families programme.
