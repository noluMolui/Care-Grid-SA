import { readFileSync, readdirSync, statSync } from 'node:fs'
import { join } from 'node:path'

const ignored = new Set(['.git', 'node_modules', 'dist', '.env', '.env.local', '.env.development', '.env.production'])
const patterns = [
  /sb_secret_[A-Za-z0-9_-]{20,}/i,
  /eyJ[A-Za-z0-9_-]{20,}\./,
  /service_role[\s_-]*(?:key|token)\s*[:=]\s*['"]?[A-Za-z0-9._-]{20,}/i,
]
const findings = []

function walk(directory) {
  for (const entry of readdirSync(directory)) {
    if (ignored.has(entry)) continue
    const path = join(directory, entry)
    if (statSync(path).isDirectory()) walk(path)
    else if (path !== join(process.cwd(), 'scripts', 'scan-secrets.mjs')) {
      const text = readFileSync(path, 'utf8')
      if (patterns.some(pattern => pattern.test(text) || pattern.test(entry))) findings.push(path)
    }
  }
}

walk(process.cwd())
if (findings.length) {
  console.error(`Potential secrets found in: ${findings.join(', ')}`)
  process.exitCode = 1
} else {
  console.log('No secrets detected')
}
