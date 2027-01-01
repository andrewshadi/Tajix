#!/usr/bin/env bash
set -euo pipefail
REPO=andrewshadi/Tajix
TARGET=6d054e9f0fb61269eee482aad22fda2a8efe9214
OLD_TAG_SHA=dd4d8b876cabb03c0a113ef43e0da0f23406b843
BASE_HASH=9c83d42b89fbd4d12730ac775bef5919b5bdf5caf96a42622b83f3a0c2440592
ISO_HASH=495aea3104012f5588567682274c37972248e820b52776eb170dc58f7a037ec4
CHECKSUM_HASH=b81b5a56ad9548dada546fda5646577961ba1c8e70f5d058001bc5998606b69f
DELTA_HASH=5a6d5c130c0a9fc995f8463bea4c4e32199a11088c4e2d45c0a237ea7a4bd285
ISO=Tajix-1.2-amd64.iso
SUM=$ISO.sha256
TEMP_ISO=Tajix-1.2-amd64-approved.iso
TEMP_SUM=$TEMP_ISO.sha256
OLD_ISO_ID=980852294
OLD_SUM_ID=980852296
REL_ID=505953009
BUGGY_ID=506382258
PRESERVE_ID=505899982
[ "${GITHUB_REPOSITORY:-}" = "$REPO" ]
[ "${GITHUB_REF:-}" = refs/heads/release/tajix-1.2-approved ]
api() { gh api "repos/$REPO/$1" "${@:2}"; }
set_name() { api "releases/assets/$1" --method PATCH -f "name=$2" --jq .name | grep -Fx "$2"; }
release() { api "releases/tags/$1"; }
assert_asset() {
  local fname="$1" hash="$2" size="$3"
  release v1.2 | jq -er --arg n "$fname" --arg d "sha256:$hash" --argjson s "$size" '
    [.assets[] | select(.name==$n and .digest==$d and .size==$s and .state=="uploaded")] |
    if length==1 then .[0].id else error("asset digest, size or state mismatch") end'
}
echo "Checking the intended repository, source commit and existing releases."
[ "$(api git/ref/heads/main --jq .object.sha)" = "$TARGET" ]
[ "$(api git/ref/tags/v1.2 --jq .object.sha)" = "$OLD_TAG_SHA" ]
release v1.1 | jq -e --argjson id "$PRESERVE_ID" '.id==$id and ([.assets[] | .id] | sort)==[980643527,980643531]' >/dev/null
release v1.2 | jq -e --argjson id "$REL_ID" '.id==$id and .draft==false and .prerelease==false and ([.assets[] | .id] | sort)==[980852294,980852296]' >/dev/null
release v1.2.1 | jq -e --argjson id "$BUGGY_ID" --arg hash "sha256:$BASE_HASH" '.id==$id and any(.assets[]; .id==983265390 and .digest==$hash and .size==1223540736)' >/dev/null

sudo apt-get update -qq
sudo apt-get install -y --no-install-recommends xdelta3 xorriso
cat .release/iso.delta.part-* > approved.xdelta
printf '%s  approved.xdelta\n' "$DELTA_HASH" | sha256sum -c -
gh release download v1.2.1 --repo "$REPO" --pattern Taj-1.2.1-amd64.iso --output base.iso
printf '%s  base.iso\n' "$BASE_HASH" | sha256sum -c -
xdelta3 -d -s base.iso approved.xdelta "$ISO"
printf '%s  %s\n' "$ISO_HASH" "$ISO" > "$SUM"
sha256sum -c "$SUM"
printf '%s  %s\n' "$CHECKSUM_HASH" "$SUM" | sha256sum -c -
[ "$(stat -c %s "$ISO")" = 1223884800 ]
xorriso -indev "$ISO" -report_el_torito plain 2>&1 | tee boot-catalog.txt
grep -q 'BIOS' boot-catalog.txt
grep -q 'UEFI' boot-catalog.txt
echo "Exact approved ISO verified."

# First stage and verify the corrected assets without modifying existing assets.
ln "$ISO" "$TEMP_ISO"
cp "$SUM" "$TEMP_SUM"
gh release upload v1.2 "$TEMP_ISO" "$TEMP_SUM" --repo "$REPO"
NEW_ISO_ID=$(assert_asset "$TEMP_ISO" "$ISO_HASH" 1223884800)
NEW_SUM_ID=$(assert_asset "$TEMP_SUM" "$CHECKSUM_HASH" 86)
echo "New assets staged and verified by GitHub: $NEW_ISO_ID $NEW_SUM_ID"

# Keep the previous assets under distinct names until public download succeeds.
set_name "$OLD_ISO_ID" Tajix-1.2-amd64-previous.iso
set_name "$OLD_SUM_ID" Tajix-1.2-amd64-previous.iso.sha256
set_name "$NEW_ISO_ID" "$ISO"
set_name "$NEW_SUM_ID" "$SUM"
[ "$(assert_asset "$ISO" "$ISO_HASH" 1223884800)" = "$NEW_ISO_ID" ]
[ "$(assert_asset "$SUM" "$CHECKSUM_HASH" 86)" = "$NEW_SUM_ID" ]
api git/refs/tags/v1.2 --method PATCH -f "sha=$TARGET" -F force=true --jq .object.sha | grep -Fx "$TARGET"
gh release edit v1.2 --repo "$REPO" --title 'Tajix 1.2' --notes-file .release/release-notes.md --latest --draft=false --prerelease=false

# Verify the public download URL, its full SHA-256 and the source tag.
curl -fsSL --retry 3 --retry-delay 2 --max-time 120 "https://github.com/$REPO/releases/download/v1.2/$SUM" -o downloaded.sha256
cmp downloaded.sha256 "$SUM"
curl -fsSL --retry 3 --retry-delay 2 --max-time 600 "https://github.com/$REPO/releases/download/v1.2/$ISO" -o verified.iso
printf '%s  verified.iso\n' "$ISO_HASH" | sha256sum -c -
cmp "$ISO" verified.iso
[ "$(api git/ref/tags/v1.2 --jq .object.sha)" = "$TARGET" ]
[ "$(api releases/latest --jq .tag_name)" = v1.2 ]
release v1.2 | jq -e '.draft==false and .prerelease==false' >/dev/null
echo "Corrected Tajix 1.2 published and full public download verified."

# Now and only now remove the obsolete 1.2 assets and buggy 1.2.1 release.
api "releases/assets/$OLD_ISO_ID" --method DELETE
api "releases/assets/$OLD_SUM_ID" --method DELETE
[ "$(release v1.2.1 | jq -r .id)" = "$BUGGY_ID" ]
gh release delete v1.2.1 --repo "$REPO" --yes
api 'releases?per_page=100' | jq -e --argjson id "$PRESERVE_ID" 'any(.[]; .tag_name=="v1.1" and .id==$id) and any(.[]; .tag_name=="v1.2") and all(.[]; .tag_name!="v1.2.1")' >/dev/null
release v1.1 | jq -e '([.assets[] | .id] | sort)==[980643527,980643531]' >/dev/null
[ "$(assert_asset "$ISO" "$ISO_HASH" 1223884800)" = "$NEW_ISO_ID" ]
[ "$(assert_asset "$SUM" "$CHECKSUM_HASH" 86)" = "$NEW_SUM_ID" ]
release v1.2 | jq -e '.assets|length==2' >/dev/null
echo "TAJIX_1_2_PUBLISHED_VERIFIED; 1.2.1 release removed; 1.1 preserved."
