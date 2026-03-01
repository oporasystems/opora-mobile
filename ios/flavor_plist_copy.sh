# Paste this into Xcode: Runner target → Build Phases → New Run Script Phase
# Place it BEFORE "Copy Bundle Resources"
# Name: Copy GoogleService-Info.plist

FLAVOR="${FLUTTER_FLAVOR:-staging}"
PLIST="${SRCROOT}/Runner/GoogleService-Info-${FLAVOR}.plist"
DEST="${BUILT_PRODUCTS_DIR}/${PRODUCT_NAME}.app/GoogleService-Info.plist"
cp "${PLIST}" "${DEST}"
