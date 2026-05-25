# 📱 App-Ads.txt Setup Instructions

This guide outlines the steps to configure and deploy your `app-ads.txt` file for the **Prayer Times App**. Implementing `app-ads.txt` (Authorized Sellers for Apps) is a standard spec provided by the **IAB Tech Lab** to prevent ad fraud and ensure ad revenue is correctly credited to your account.

---

## 🛠️ Step 1: Verification of app-ads.txt

The `app-ads.txt` file has been created at the following location in your project:
📁 `prayer_times_app/web/app-ads.txt`

The file contains the following authorized publisher line:
```text
google.com, pub-5290024709923218, DIRECT, f08c47fec0942fa0
```

> [!NOTE]
> For Flutter Web projects, placing files in the `web/` directory ensures they are copied directly to the root of the build directory during `flutter build web`.

---

## 🌐 Step 2: Publish on Developer Website

You must host the `app-ads.txt` file at the root of the developer website associated with your app store listings.

1. **Deploy the File:** Upload `app-ads.txt` to the root directory of your developer website.
   * **Target URL:** `https://yourdomain.com/app-ads.txt`
2. **Subdomain Handling:** If your site uses a subdomain, AdMob can crawl it (e.g., `https://sub.yourdomain.com/app-ads.txt`), but ensure it redirects or resolves correctly.
3. **Verify Access:** Open a web browser and navigate to `https://yourdomain.com/app-ads.txt` to confirm that the file displays the AdMob publisher line correctly in plain text.

---

## 🏬 Step 3: Match Store Listings

Google AdMob and other ad networks identify your developer website by looking at your application's store listing on **Google Play Store** and **Apple App Store**.

1. Log into your **Google Play Console** and **Apple App Store Connect**.
2. Go to the store listing page for your app.
3. Ensure the **Developer Website** field is set to the exact domain hosting your file:
   * **Correct Website Entry:** `https://yourdomain.com` (or `yourdomain.com`)
   * **Avoid:** Linking to social media profiles, GitHub repositories (unless using GitHub Pages custom domains), or generic links.
4. Save and publish any listing changes.

---

## 🔍 Step 4: Trigger crawling & verify on AdMob

Once the file is published and the store listing is updated, Google will crawl your `app-ads.txt` file.

1. Go to your **Google AdMob Console**.
2. Click **Apps** in the sidebar, then click **View all apps**.
3. Select the **app-ads.txt** tab at the top.
4. Check the status of your app:
   * **Crawl Status:** It will show whether the crawler successfully fetched the file.
   * **Actions:** If recently updated, you can click **Search for updates** or **Recrawl** to force AdMob to fetch the file immediately.
5. Wait for the status to change to a green **Authorized** checkmark. (Crawling typically takes a few hours to 24 hours to reflect).

---

## ⚠️ Troubleshooting Checklist

* **Plain Text Content-Type:** Ensure your web server serves `app-ads.txt` with a `text/plain` HTTP Content-Type.
* **HTTP Status Code:** Ensure the server returns a `200 OK` status code. A `404 Not Found` or server redirects can block crawling.
* **Spelling:** Double check the file name is exactly `app-ads.txt` (all lowercase, no spaces).
