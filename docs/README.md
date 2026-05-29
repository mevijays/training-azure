# Azure — Sample Exams

Practice exams for both the **AZ-900 Azure Fundamentals** and **AZ-104 Azure Administrator** certifications, in two formats.

| Format | Best for |
|---|---|
| 🎮 **Interactive web simulator** ([index.html](index.html)) | Realistic exam experience with navigator, mark-for-review, submit & scoring. Deploy to GitHub Pages. |
| 📄 **Markdown with reveal-on-click answers** ([az-900-exam.md](az-900-exam.md) / [az-104-exam.md](az-104-exam.md)) | Reading on GitHub directly, printing, or studying offline. |

Both formats contain the **same 85 questions** (30 AZ-900 + 55 AZ-104).

---

## 🚀 Deploy the interactive simulator on GitHub Pages

The `docs/` folder is a self-contained static site. The landing page lets the user pick AZ-900 or AZ-104.

### Option A: GitHub Pages from the repo (recommended)

GitHub Pages supports only two source folders: **root** (`/`) or **`/docs`**. This site uses **`/docs`**.

1. Push the repo to GitHub.
2. In the repo, go to **Settings → Pages**.
3. Under **Source**, choose **Deploy from a branch**.
4. Set **Branch** = `main`, **Folder** = `/docs`. Save.
5. After ~30 seconds, your exams will be live at:
   ```
   https://<your-user>.github.io/<repo-name>/
   ```
   (The `/docs` folder becomes the site root — no `/docs/` suffix in the URL.)

### Option B: Run locally

```bash
cd docs/
python3 -m http.server 8080
# then open http://localhost:8080/
```

(Direct `file://` access won't work because the page fetches JSON — needs an HTTP server.)

---

## What the simulator looks like

- **Landing**: two cards — AZ-900 and AZ-104. Click to start.
- **Exam**: one question per screen, with progress in header, navigator on the right, mark-for-review + submit buttons.
- **Submit confirmation modal** warns about unanswered questions.
- **Results page**: animated score ring, **PASS** / **FAIL** banner (fail if < 70%), per-question color grid (green = correct, red = wrong).
- **Review mode** walks every question with your answer vs correct + explanation.
- **Retry** restarts fresh.

Fully responsive.

---

## Files

```
docs/
├── index.html              ← entry point (open this)
├── manifest.json           ← lists the two exams shown on the landing
├── questions-az900.json    ← 30 AZ-900 questions
├── questions-az104.json    ← 55 AZ-104 questions
├── az-900-exam.md          ← AZ-900 markdown version
├── az-104-exam.md          ← AZ-104 markdown version
├── README.md               ← this file
├── .nojekyll               ← tells GitHub Pages to skip Jekyll
└── assets/
    ├── style.css           ← all CSS
    └── app.js              ← all JS
```

No external dependencies. No build step.

---

## Format match to the real exams

| | AZ-900 real | AZ-900 sample | AZ-104 real | AZ-104 sample |
|---|---|---|---|---|
| Questions | 40-60 | 30 | 40-60 | 55 |
| Time | ~60 min | untimed | 100 min | untimed |
| Format | MCQ + multi-select + T/F + case | Same mix | MCQ + multi-select + case + occasional lab | Same mix (no labs) |
| Pass | 700/1000 (~70%) | ≥ 21/30 | 700/1000 (~70%) | ≥ 39/55 |

## AZ-104 question breakdown (matches official 2026 weights)

| Domain | Weight | Questions |
|---|---|---|
| Identity + governance | 20-25% | 12 |
| Storage | 15-20% | 10 |
| Compute | 20-25% | 14 |
| Networking | 15-20% | 11 |
| Monitor + maintain | 10-15% | 8 |

## AZ-900 question breakdown

| Domain | Weight | Questions |
|---|---|---|
| Cloud concepts | 25-30% | 9 |
| Azure architecture & services (incl. AI) | 35-40% | 12 |
| Management & governance | 30-35% | 9 |

## Disclaimer

Original questions modeled on the official 2026 skills outlines. NOT taken from any live exam. Also use:
- AZ-900 practice: https://learn.microsoft.com/credentials/certifications/azure-fundamentals/practice/assessment
- AZ-104 practice: https://learn.microsoft.com/credentials/certifications/azure-administrator/practice/assessment

## Navigation

- ⬅ [Repo README](../README.md)
- ⬅ [Course content](../course-content/README.md)
- ⬅ [Exam prep guide](../course-content/exam-prep.md)
- 📄 [AZ-900 markdown](az-900-exam.md) | [AZ-104 markdown](az-104-exam.md)
- 🎮 [Launch interactive exam](index.html)
