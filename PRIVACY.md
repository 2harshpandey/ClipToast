# Privacy Policy for ClipToast

**Effective Date:** December 20, 2026  
**Repository:** https://github.com/2harshpandey/ClipToast  
**Maintainer:** Harsh Pandey (`2harshpandey`)

ClipToast is a free, open-source, locally executed Windows clipboard media downloader. ClipToast does not operate any backend servers, user accounts, analytics, or telemetry services.

---

## 1. Data Accessed, Stored, and Processed Locally

All core functionality runs locally on your Windows device under your user profile (`%LOCALAPPDATA%\ClipToast` or your portable folder):

- **Clipboard Access (On-Demand Only):** ClipToast reads your Windows clipboard only when you explicitly initiate a download (by pressing `Ctrl+Alt+G`, `Ctrl+Alt+A`, `Ctrl+Alt+M`, or clicking the system tray icon/menu). It extracts only an `http://` or `https://` URL to pass to `yt-dlp`. Clipboard contents are never monitored continuously in the background or sent to the ClipToast maintainer.
- **Configuration (`config.txt`):** Stores your local preferences (download folder path, max video resolution, subtitle preference, startup setting, browser cookie selection, update URL, and timestamps of last update checks).
- **Local Logs & Activity History (`log.txt`):** Stores local operational and diagnostic logs (timestamps, requested media URLs, download completion/error messages, tool update status, and FFmpeg errors). `log.txt` is automatically rotated/removed once it exceeds 1 MB.
- **Temporary Working Files (`%TEMP%\cliptoast_*`):** Temporary folders and JSON state/error files (`cliptoast_task_*.json`, `cliptoast_err_*.json`) are created in your Windows `%TEMP%` directory during active downloads and cleaned up automatically after completion or during periodic cleanup.
- **Downloaded Media:** Saved locally to your chosen download folder (default: `%USERPROFILE%\Downloads\ClipToast Downloads`).

---

## 2. Browser Cookies & Session Handling

Cookie support is **optional** and **disabled by default**. When enabled in ClipToast Settings to access private, age-restricted, or account-locked media:

- **Firefox Auto-Detect:** When you choose Firefox in Settings, ClipToast passes `--cookies-from-browser firefox` to `yt-dlp`, which reads local Firefox session cookies solely to authenticate media requests with the target site.
- **Imported `cookies.txt` (Chrome, Brave, Edge, etc.):** If you import/merge a Netscape-format `cookies.txt` file, it is stored locally at `%LOCALAPPDATA%\ClipToast\cookies.txt` (and/or the app root folder). ClipToast inspects domain and cookie names locally only to display which sites have active sessions in Settings, strips UTF-8 BOM headers if present, and passes the file to `yt-dlp --cookies`.
- **No Sharing with ClipToast:** ClipToast never transmits, uploads, or shares your cookies with the maintainer or any analytics/third-party service. Cookies are sent by `yt-dlp` solely to the specific media platform corresponding to the URL you chose to download.

---

## 3. Data Transmitted & Third Parties Involved

ClipToast has **no telemetry, advertising, or tracking SDKs**. Network connections occur only for the following user-initiated or configurable purposes:

1. **Target Media Platforms (via `yt-dlp`):**
   - **Data transmitted:** The media URL you selected, standard HTTP/client headers, and (only if you enabled cookies) relevant session cookies for that site.
   - **Purpose:** Fetching media streams, metadata, thumbnails, and subtitles directly from the platform (e.g., YouTube, Instagram, TikTok, Reddit, etc.).
   - **Third-party policies:** Direct requests to those platforms are governed by the respective platform's privacy policy.

2. **Application & Tool Updates (GitHub and Official Mirrors):**
   - **ClipToast App Updates:** By default (`AutoUpdate=1`), ClipToast periodically checks `https://github.com/2harshpandey/ClipToast/releases/latest/download/latest.json` (every 6+ hours when triggered, or manually via **Check for updates** in Settings) and downloads signed `.zip` update packages verified with RSA SHA-256.
   - **`yt-dlp` Updates:** Periodically (every 72+ hours) runs `yt-dlp -U` to download extractor updates from the official `yt-dlp/yt-dlp` GitHub repository.
   - **Tool Setup / Reinstall (`install-tools.ps1`):** During installation or when reinstalling dependencies in Settings, ClipToast downloads `yt-dlp` (`github.com/yt-dlp/yt-dlp`), `FFmpeg`/`ffprobe` (`github.com/yt-dlp/FFmpeg-Builds`, `github.com/FFmpeg-Builds/FFmpeg-Builds`, or `gyan.dev`), and `Deno` (`github.com/denoland/deno`).
   - **Data transmitted:** Standard HTTPS request metadata (such as your IP address and User-Agent) received by GitHub or those official download mirrors. No personal identifiers or usage telemetry are attached by ClipToast.

---

## 4. Optional (Opt-In) Error Reporting

If a download fails, ClipToast may display a **Report issue** button in the Windows toast notification:

- **Strictly Manual & Opt-In:** Nothing is ever sent automatically. Error details are only prepared when you click **Report issue**.
- **What is Included:** Clicking **Report issue** opens a pre-filled GitHub New Issue page (`https://github.com/2harshpandey/ClipToast/issues/new`) in your default browser containing:
  - Target platform name (e.g., YouTube, Instagram) and sanitized error summary
  - ClipToast version, `yt-dlp` version, and Windows OS version/build/architecture
  - Up to the last 10 lines (maximum 900 characters) of sanitized `yt-dlp` log output, with your Windows username and `%USERPROFILE%` path replaced by `<user>` and `C:\Users\<user>`
- **Review Before Submitting:** Nothing is published until you review the pre-filled form in your browser and submit the GitHub issue under your own GitHub account.

---

## 5. Data Retention, Deletion, and User Controls

You retain full control over all local data and network behaviors:

- **Disable or Clear Cookies:** Open **Settings**, set the browser cookie dropdown to **None**, and click **Clear** to delete imported `cookies.txt` files (or manually delete `%LOCALAPPDATA%\ClipToast\cookies.txt`).
- **Disable Automatic Updates:** Open **Settings**, uncheck **Install app updates automatically**, and save (or set `AutoUpdate=0` in `config.txt`).
- **Delete Logs & Temporary Data:** Delete `log.txt`, `config.txt`, or `%TEMP%\cliptoast_*` files at any time.
- **Complete Removal:** Uninstalling ClipToast via Windows **Installed apps** (or `Uninstall.exe`) removes `%LOCALAPPDATA%\ClipToast` (app files, config, logs, and imported cookies), Windows Registry entries, Start Menu shortcuts, and temporary `cliptoast_*` folders in `%TEMP%`. Your downloaded media files in `ClipToast Downloads` remain untouched unless you delete them manually.

---

## 6. Contact & Policy Updates

If you have questions or privacy concerns, please open an issue at https://github.com/2harshpandey/ClipToast/issues or contact the maintainer via https://github.com/2harshpandey/ClipToast/security.

Material changes to this policy will be published at this URL in the ClipToast repository.
