# Campus Lost & Found — User Manual

A simple guide to using the app. Screenshots are in `docs/screenshots/`.

---

## 1. Installing the app

1. Copy `release/campus_lost_and_found.apk` to your Android phone.
2. Tap the file in your **Files** app and tap **Install**.
3. If Android asks, allow **"Install from unknown sources"** for that app, then tap **Install** again.
4. Open **Campus Lost & Found** from your app drawer.

The app works fully offline — all data is stored on your device.

---

## 2. Browsing found items (Found Items tab)

![Found Items](screenshots/01_browse_found_items.png)

- The **Found Items** tab lists every found item, newest first.
- Use the **search bar** to find an item by name.
- Use the **dropdowns** to filter by **category**, **location**, and **date range** (e.g. Last 7 Days).
- Tap any item card to open its details.

## 3. Viewing item details & claiming

![Item Details](screenshots/05_item_details.png)

- The details screen shows the item's name, category, location, date found, description, and photo (if any).
- Tap **Claim This Item** to request it:
  1. Enter your **name** and **student ID**.
  2. Upload a photo of your **student ID** as proof.
  3. Tap **Submit Claim**.
- The item is marked **Pending Claim** until staff review your request.

## 4. Reporting a found item (Log Item tab)

![Log Item Form](screenshots/03_log_item_form.png)

1. Open the **Log Item** tab.
2. Fill in:
   - **Item Name** — at least 3 characters.
   - **Category** — pick from the dropdown.
   - **Location Found** — where on campus you found it.
   - **Date Found** — tap the calendar field to pick a date (future dates are not allowed).
   - **Description** — at least 10 characters.
   - **Photo** (optional) — tap **Attach Photo**; images must be under 1 MB.
3. Tap **Submit Found Item**. A confirmation appears and the item is added to the list.

### Validation errors

![Validation](screenshots/04_log_item_validation.png)

If a field is filled incorrectly, the form shows a red error message under that field and the item is **not** saved until every error is fixed.

## 5. Home tab

![Home](screenshots/02_home.png)

- A quick overview of the portal with shortcuts to browse found items and log new ones.

## 6. Staff portal (Staff tab)

![Staff Login](screenshots/06_staff_login.png)

Campus staff can manage claims:

1. Open the **Staff** tab.
2. Log in with the staff account:
   - **Email:** `staff@campus.edu`
   - **PIN:** `campus2024`
   *(Demo credentials for the class project — a real deployment would use a secure backend.)*
3. Staff can:
   - **Approve** a claim → the item is marked **Claimed** and competing pending claims are auto-rejected.
   - **Reject** a claim → the item returns to **Unclaimed** if no other claims are pending.
   - **Delete** items that were logged by mistake.
   - **Reset demo data** to restore the sample items.

## 7. Tips

- Items stay on your device permanently until deleted or the app is uninstalled.
- If anything looks wrong, use **Reset Demo Data** in the Staff tab to restore the original 6 sample items.
