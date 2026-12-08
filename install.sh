#!/usr/bin/env bash
set -euo pipefail

# install.sh - Installer for opencode-skills

SKILLS_DIR="${HOME}/.config/opencode/skills"
REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "Installing opencode-skills to ${SKILLS_DIR}..."
mkdir -p "${SKILLS_DIR}"

if [ -f "${REPO_DIR}/skills.json" ]; then
  # If jq is available, read and install each skill listed in skills.json
  if command -v jq &> /dev/null; then
    skills=$(jq -r '.skills[].path' "${REPO_DIR}/skills.json")
    for skill_path in ${skills}; do
      if [ -f "${REPO_DIR}/${skill_path}" ]; then
        skill_name=$(basename "$(dirname "${REPO_DIR}/${skill_path}")")
        target_dir="${SKILLS_DIR}/${skill_name}"
        mkdir -p "${target_dir}"
        cp "${REPO_DIR}/${skill_path}" "${target_dir}/SKILL.md"
        echo "Installed skill: ${skill_name}"
      fi
    done
  else
    # Fallback if jq is not present: copy all directories inside skills/
    for skill_dir in "${REPO_DIR}/skills/"*; do
      if [ -d "${skill_dir}" ]; then
        skill_name=$(basename "${skill_dir}")
        target_dir="${SKILLS_DIR}/${skill_name}"
        mkdir -p "${target_dir}"
        if [ -f "${skill_dir}/SKILL.md" ]; then
          cp "${skill_dir}/SKILL.md" "${target_dir}/SKILL.md"
          echo "Installed skill: ${skill_name}"
        fi
      fi
    done
  fi
else
  echo "Error: skills.json not found in repository." >&2
  exit 1
fi

echo "Installation complete!"
