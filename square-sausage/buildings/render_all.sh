find . -type f -name "*.yaml" -print0 | while IFS= read -r -d '' f; do
  pixelbuilding "$f"
done