#!/bin/bash
# ============================================================
# GitHub Setup Script — AI Coaching Group 4
# Run this once from your Terminal to create the repo and push
# ============================================================

TOKEN="${GITHUB_TOKEN:-}"   # export GITHUB_TOKEN=ghp_... before running
REPO_NAME="AI-Coaching-Group-4"
FOLDER="$(cd "$(dirname "$0")" && pwd)"

echo "============================================"
echo "  AI Coaching Group 4 — GitHub Setup"
echo "============================================"

# Step 1: Get GitHub username
echo ""
echo "[1/4] Authenticating with GitHub..."
USERNAME=$(curl -s -H "Authorization: token $TOKEN" \
  -H "Accept: application/vnd.github.v3+json" \
  https://api.github.com/user | python3 -c "import sys,json; print(json.load(sys.stdin)['login'])")

if [ -z "$USERNAME" ]; then
  echo "❌ Could not authenticate. Check your token."
  exit 1
fi
echo "✅ Authenticated as: $USERNAME"

# Step 2: Create the GitHub repository
echo ""
echo "[2/4] Creating repository '$REPO_NAME'..."
RESULT=$(curl -s -X POST \
  -H "Authorization: token $TOKEN" \
  -H "Accept: application/vnd.github.v3+json" \
  https://api.github.com/user/repos \
  -d "{\"name\":\"$REPO_NAME\",\"description\":\"AI Strategy & Implementation — Advanced AI Coaching Group 4\",\"private\":false,\"auto_init\":false}")

CREATED=$(echo "$RESULT" | python3 -c "import sys,json; d=json.load(sys.stdin); print(d.get('full_name','ERROR: '+d.get('message','unknown')))")
echo "✅ Repository: $CREATED"

# Step 3: Init git and commit
echo ""
echo "[3/4] Initializing git repository..."
cd "$FOLDER"

# Remove existing git if any
rm -rf .git

git init -b main
git config user.email "mehdi.boulaymen@gmail.com"
git config user.name "Mehdi Boulaymen"

# Add all files
git add README.md
git add phase1/
git add phase2/
git add phase3/
git add phase4/
git add phase5/

# Add gitkeep files for empty folders
for dir in phase2/thesis phase3/prototype phase4/mcp phase5/presentation phase1/raw-markdown phase1/distilled-markdown phase1/synthesis; do
  mkdir -p "$dir"
  touch "$dir/.gitkeep"
  git add "$dir/.gitkeep"
done

git commit -m "feat: initial commit — Phase 1 research PDFs and project structure

- Add 5 dense PDFs covering Anthropic legal offering and OpenAI Frontier
- PDF1: Anthropic Financials Deep Dive (Sacra, SaaStr)
- PDF2: OpenAI Frontier Platform (TechCrunch, CNBC, eesel.ai)
- PDF3: Anthropic Legal Service Offering (Bloomberg, Artificial Lawyer)
- PDF4: Compute Economics & Burn Rate Comparison (AI After Hours, WSJ)
- PDF5: OpenAI Revenue & Business Model (Fortune, Cryptopolitan)
- Add project README with full folder structure and phase tracker
- Add phase1/raw-research/README with document index"

# Step 4: Push to GitHub
echo ""
echo "[4/4] Pushing to GitHub..."
git remote add origin "https://$TOKEN@github.com/$USERNAME/$REPO_NAME.git"
git push -u origin main

echo ""
echo "============================================"
echo "  ✅ Done! Your repo is live at:"
echo "  https://github.com/$USERNAME/$REPO_NAME"
echo "============================================"
