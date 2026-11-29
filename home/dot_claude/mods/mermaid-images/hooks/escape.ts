// In a sequence diagram Mermaid drops everything after a bare '#' on its line,
// so "Muxify #1, which no longer runs" draws as "Muxify". '#35;' is the entity
// Mermaid draws as '#'. Entities already written, such as '#quot;', stay.
const BARE_HASH = /#(?!\w+;)/g
const SEQUENCE_HEADER = /^\s*sequenceDiagram\b/

export function escapeHashes(source: string): string {
  const lines = source.split('\n')
  const header = headerLine(lines)
  if (header === -1 || !SEQUENCE_HEADER.test(lines[header]!)) return source

  return lines
    .map((line, at) => (at <= header || line.trim().startsWith('%%') ? line : line.replace(BARE_HASH, '#35;')))
    .join('\n')
}

// Front matter, directives and comments can come before the line that names the diagram type.
function headerLine(lines: string[]) {
  let inFrontMatter = false
  for (let at = 0; at < lines.length; at++) {
    const line = lines[at]!.trim()
    if (line === '---') {
      inFrontMatter = !inFrontMatter
      continue
    }
    if (inFrontMatter || line === '' || line.startsWith('%%')) continue

    return at
  }

  return -1
}
