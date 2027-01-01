#!/bin/bash
#
# Makes the key that signs Dead Acres for Google Play, and puts it into this
# repository's secrets, where .github/workflows/play-store.yml finds it.
# The owner runs this once, in a GitHub Codespace. See docs/play-store.md.
#
# The key stays out of the repository: it is written to the home folder, and
# *.keystore is ignored by git as well. A copy to download goes into KEY-TO-DOWNLOAD,
# which git is told to leave out.
#
#   bash scripts/make_upload_key.sh             makes the key and stores it
#   bash scripts/make_upload_key.sh --store     only stores the key made before
#   bash scripts/make_upload_key.sh --reset     makes a new key, after the old one
#                                               was lost or seen by someone else

set -euo pipefail

REPO="${REPO:-CrimsonFiend921/Dead-Acres}"
FOLDER="${HOME}/dead-acres-key"
KEY="${FOLDER}/upload.keystore"
PASSWORD_FILE="${FOLDER}/password.txt"
CERTIFICATE="${FOLDER}/upload_certificate.pem"
MODE="${1:-}"

for tool in keytool gh openssl; do
  command -v "${tool}" > /dev/null || { echo "This needs ${tool}. A GitHub Codespace has it."; exit 1; }
done

umask 077
mkdir -p "${FOLDER}"

if [ "${MODE}" = "--reset" ] && [ -f "${KEY}" ]; then
  old="${FOLDER}/old-$(date +%Y%m%d-%H%M%S)"
  mkdir "${old}"
  mv "${KEY}" "${PASSWORD_FILE}" "${CERTIFICATE}" "${old}/"
fi

if [ -f "${KEY}" ]; then
  echo "Using the key made before, in ${FOLDER}."
elif [ "${MODE}" = "--store" ]; then
  echo "There is no key in ${FOLDER} yet. Run this without --store first."
  exit 1
else
  # Letters and digits only, so that nothing needs quoting anywhere.
  password="$(openssl rand -hex 16)"
  printf '%s' "${password}" > "${PASSWORD_FILE}"
  # The password goes in through a file, so that it never shows in a list of programs.
  keytool -genkeypair -keystore "${KEY}" -alias upload -keyalg RSA -keysize 4096 \
    -validity 10000 -storetype PKCS12 -dname "CN=Dead Acres, O=Crimson Games" \
    -storepass:file "${PASSWORD_FILE}" > /dev/null 2>&1
  keytool -export -rfc -keystore "${KEY}" -alias upload \
    -storepass:file "${PASSWORD_FILE}" -file "${CERTIFICATE}" > /dev/null 2>&1
  echo "The key is made, in ${FOLDER}."
fi

# A Codespace's own sign-in may not change secrets, so gh asks once in the browser.
unset GITHUB_TOKEN GH_TOKEN
if ! gh auth status > /dev/null 2>&1; then
  echo
  echo "GitHub now shows a short code. Open the link, type the code, and allow it."
  gh auth login --hostname github.com --git-protocol https --web --scopes repo
fi

base64 -w0 "${KEY}" | gh secret set ANDROID_KEYSTORE_BASE64 --repo "${REPO}"
printf 'upload' | gh secret set ANDROID_KEYSTORE_USER --repo "${REPO}"
gh secret set ANDROID_KEYSTORE_PASSWORD --repo "${REPO}" < "${PASSWORD_FILE}"
# The sign-in could change the repository, so it doesn't stay behind.
gh auth logout --hostname github.com > /dev/null 2>&1 || true

# The list of files in a Codespace only shows the project, so a copy waits there for the
# download. Git is told to leave it out.
COPY="$(git rev-parse --show-toplevel)/KEY-TO-DOWNLOAD"
mkdir -p "${COPY}"
grep -qx "/KEY-TO-DOWNLOAD/" "$(git rev-parse --git-path info/exclude)" 2> /dev/null \
  || echo "/KEY-TO-DOWNLOAD/" >> "$(git rev-parse --git-path info/exclude)"
cp "${KEY}" "${PASSWORD_FILE}" "${COPY}/"

cat <<EOF

Done. GitHub can now sign Dead Acres for Google Play.

Save a copy in a safe place of your own, such as a password manager. In the list
of files on the left, open KEY-TO-DOWNLOAD, then right-click (on a phone: press and
hold) each of the two files and choose Download. Delete the Codespace afterward.
Never paste them into a chat, and never add them to the repository.
EOF
if [ "${MODE}" = "--reset" ]; then
  echo
  echo "Google needs to know the new key: in Play Console, on the page of Play app"
  echo "signing, choose Request upload key reset and upload"
  echo "  ${CERTIFICATE}"
fi
