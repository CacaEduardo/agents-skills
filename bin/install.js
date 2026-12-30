#!/usr/bin/env node

import fs from 'fs';
import path from 'path';
import { fileURLToPath } from 'url';
import inquirer from 'inquirer';

const packageDir = path.join(path.dirname(fileURLToPath(import.meta.url)), '..');
const claudeDir = path.join(process.cwd(), '.claude');
const legacySkillsDir = path.join(process.cwd(), '.agents', 'skills');

// Pastas de que os orquestradores dependem, além da própria skill.
const ORCHESTRATOR_DIRS = ['agents', 'hooks', 'orchestrator'];
const ORCHESTRATORS = ['plan-orchestrator', 'task-orchestrator'];

// Skills que leem arquivos de outra skill.
const REQUIRED_SKILLS = {
  'create-prd': ['document-plan'],
  'plan-orchestrator': ['document-plan'],
};

function listSkills() {
  return fs
    .readdirSync(path.join(packageDir, 'skills'), { withFileTypes: true })
    .filter((entry) => entry.isDirectory())
    .map((entry) => entry.name)
    .sort();
}

function copyDir(src, dest) {
  fs.mkdirSync(dest, { recursive: true });
  for (const entry of fs.readdirSync(src, { withFileTypes: true })) {
    const srcPath = path.join(src, entry.name);
    const destPath = path.join(dest, entry.name);
    if (entry.isDirectory()) {
      copyDir(srcPath, destPath);
    } else {
      fs.copyFileSync(srcPath, destPath);
      if (/\.(sh|py)$/.test(entry.name)) fs.chmodSync(destPath, 0o755);
    }
  }
}

function install(relativePath) {
  console.log(`✓ Installing ${relativePath}...`);
  copyDir(path.join(packageDir, relativePath), path.join(claudeDir, relativePath));
}

async function selectSkills(available) {
  if (process.argv.includes('--all')) return available;

  const { skills } = await inquirer.prompt([
    {
      type: 'checkbox',
      name: 'skills',
      message: '📦 Select skills to install:',
      choices: available,
      validate: (answer) => answer.length > 0 || 'You must select at least one skill',
    },
  ]);
  return skills;
}

async function main() {
  console.log('\n🚀 Agents Skills Installer\n');

  const selected = await selectSkills(listSkills());
  const skills = [...new Set(selected.flatMap((name) => [name, ...(REQUIRED_SKILLS[name] ?? [])]))].sort();

  console.log(`\n📥 Installing to ${claudeDir}\n`);
  skills.forEach((name) => install(path.join('skills', name)));
  if (skills.some((name) => ORCHESTRATORS.includes(name))) {
    ORCHESTRATOR_DIRS.forEach(install);
  }

  console.log('\n✅ Installation complete!\n');

  if (fs.existsSync(legacySkillsDir)) {
    console.log('⚠️  Este projeto tem skills da versão antiga em .agents/skills/.');
    console.log('   Revise e remova as que vieram deste instalador: a setup-claude-md pode copiá-las por cima das novas.\n');
  }
}

main().catch((error) => {
  console.error('❌ Error:', error.message);
  process.exit(1);
});
