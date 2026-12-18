# Publishing this repository

## 1. Create the repository

1. Sign in to GitHub and click **+ → New repository**
2. Name it `cybersecurity-projects`
3. Description: "Cybersecurity portfolio: SIEM detection engineering, Active Directory attack simulation, vulnerability management, incident response and automation — built in an isolated home lab."
4. Choose **Public** — employers need to see it
5. Do not add a README (you already have one)
6. Click **Create repository**

## 2. Push the folder

```bash
git init
git add .
git commit -m "Add cybersecurity projects: SOC lab, Active Directory, vulnerability management, incident response, automation, hardening"
git branch -M main
git remote add origin https://github.com/MoinSyed19/cybersecurity-projects.git
git push -u origin main
```

## 3. Pin it on your profile

Go to your GitHub profile → **Customize your pins** → select this repository.

## 4. Add it to your resume and portfolio

Use the same URL in the resume's project section and on your portfolio page, so a recruiter
who clicks from either lands in the same place.

## 5. Before you push — the safety check

Run these in the project folder and fix anything they find:

```bash
grep -ri "api_key\|apikey\|password" . --include="*.py" --include="*.md" --include="*.sh"
grep -ri "env" .gitignore
```

The `.env` file must be excluded. An API key committed to a public repository is
compromised the moment it is pushed, even if you delete it later — the commit history keeps
it.

## 6. Commit as you build

Do not push everything in one commit at the end:

```bash
git add .
git commit -m "Project 1: 10 detection rules written and validated with Atomic Red Team"
git push
```

A commit history showing work over weeks is evidence of real effort. One large upload
looks like something copied.
