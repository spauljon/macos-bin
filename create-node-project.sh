#!/bin/bash

set -e

PROJECT_NAME=${1:-"my-node-ts-project"}
echo "🚀 Setting up Node.js TypeScript ESM project: $PROJECT_NAME"

# Create project directory
mkdir -p "$PROJECT_NAME"
cd "$PROJECT_NAME"

# Initialize package.json with ESM support
echo "📄 Creating package.json..."
cat > package.json << EOF
{
  "name": "$PROJECT_NAME",
  "version": "1.0.0",
  "description": "A modern Node.js TypeScript project with ESM support",
  "type": "module",
  "main": "dist/index.js",
  "scripts": {
    "build": "tsc",
    "start": "node dist/index.js",
    "dev": "tsx watch src/index.ts",
    "clean": "rm -rf dist",
    "type-check": "tsc --noEmit",
    "lint": "eslint src --ext .ts",
    "lint:fix": "eslint src --ext .ts --fix",
    "test": "vitest",
    "test:coverage": "vitest --coverage"
  },
  "keywords": ["typescript", "node", "esm"],
  "author": "",
  "license": "MIT",
  "engines": {
    "node": ">=18.0.0"
  }
}
EOF

# Install dependencies
echo "📥 Installing dependencies..."
npm install -D typescript @types/node tsx eslint @typescript-eslint/parser @typescript-eslint/eslint-plugin prettier vitest @vitest/coverage-v8

# Create TypeScript configuration
echo "⚙️  Creating TypeScript configuration..."
cat > tsconfig.json << EOF
{
  "compilerOptions": {
    "target": "ES2022",
    "module": "ESNext",
    "moduleResolution": "Node",
    "allowSyntheticDefaultImports": true,
    "esModuleInterop": true,
    "allowImportingTsExtensions": false,
    "resolveJsonModule": true,
    "isolatedModules": true,
    "noEmit": false,
    "outDir": "./dist",
    "rootDir": "./src",
    "strict": true,
    "skipLibCheck": true,
    "forceConsistentCasingInFileNames": true,
    "declaration": true,
    "declarationMap": true,
    "sourceMap": true,
    "removeComments": true,
    "noImplicitAny": true,
    "noImplicitReturns": true,
    "noImplicitThis": true,
    "noUnusedLocals": true,
    "noUnusedParameters": true,
    "exactOptionalPropertyTypes": true
  },
  "include": ["src/**/*"],
  "exclude": ["node_modules", "dist", "**/*.test.ts"]
}
EOF

# Create ESLint configuration
echo "🔍 Creating ESLint configuration..."
cat > .eslintrc.ts << EOF
export default {
  env: {
    es2022: true,
    node: true,
  },
  extends: [
    "eslint:recommended",
    "plugin:@typescript-eslint/recommended"
  ],
  parser: "@typescript-eslint/parser",
  parserOptions: {
    ecmaVersion: "latest",
    sourceType: "module",
  },
  plugins: ["@typescript-eslint"],
  rules: {
    "@typescript-eslint/no-unused-vars": "error",
    "@typescript-eslint/explicit-function-return-type": "warn",
    "@typescript-eslint/no-explicit-any": "warn",
  },
};
EOF

# Create Prettier configuration
echo "💅 Creating Prettier configuration..."
cat > .prettierrc << EOF
{
  "semi": true,
  "trailingComma": "es5",
  "singleQuote": true,
  "printWidth": 80,
  "tabWidth": 2,
  "useTabs": false
}
EOF

# Create Vitest configuration
echo "🧪 Creating Vitest configuration..."
cat > vitest.config.ts << EOF
import { defineConfig } from 'vitest/config';

export default defineConfig({
  test: {
    environment: 'node',
    globals: true,
    coverage: {
      provider: 'v8',
      reporter: ['text', 'json', 'html'],
    },
  },
});
EOF

# Create source directory and files
echo "📁 Creating project structure..."
mkdir -p src

# Create main index file
cat > src/index.ts << EOF
#!/usr/bin/env node

/**
 * Main application entry point
 */
async function main(): Promise<void> {
  console.log('🎉 Hello from TypeScript with ESM!');
  console.log('Node version:', process.version);
  console.log('Platform:', process.platform);
  
  // Example async operation
  const message = await getWelcomeMessage();
  console.log(message);
}

/**
 * Get a welcome message asynchronously
 */
async function getWelcomeMessage(): Promise<string> {
  return new Promise((resolve) => {
    setTimeout(() => {
      resolve('Welcome to your new TypeScript ESM project! 🚀');
    }, 100);
  });
}

// Example of importing JSON (requires resolveJsonModule: true)
// import packageJson from '../package.json' assert { type: 'json' };

// Run the application
if (import.meta.url === \`file://\${process.argv[1]}\`) {
  main().catch((error) => {
    console.error('❌ Application error:', error);
    process.exit(1);
  });
}

export { main, getWelcomeMessage };
EOF

# Create a sample test file
mkdir -p src/__tests__
cat > src/__tests__/index.test.ts << EOF
import { describe, it, expect } from 'vitest';
import { getWelcomeMessage } from '../index.js';

describe('main functions', () => {
  it('should return welcome message', async () => {
    const message = await getWelcomeMessage();
    expect(message).toContain('Welcome');
    expect(message).toContain('TypeScript ESM');
  });
});
EOF

# Create utility file example
cat > src/utils.ts << EOF
/**
 * Utility functions for the application
 */

/**
 * Format a date string
 */
export function formatDate(date: Date): string {
  return date.toISOString().split('T')[0];
}

/**
 * Sleep for specified milliseconds
 */
export function sleep(ms: number): Promise<void> {
  return new Promise((resolve) => setTimeout(resolve, ms));
}

/**
 * Check if a value is defined and not null
 */
export function isDefined<T>(value: T | null | undefined): value is T {
  return value !== null && value !== undefined;
}
EOF

# Create .gitignore
echo "🚫 Creating .gitignore..."
cat > .gitignore << EOF
# Dependencies
node_modules/
npm-debug.log*
yarn-debug.log*
yarn-error.log*

# Build outputs
dist/
build/

# Runtime data
pids
*.pid
*.seed
*.pid.lock

# Coverage directory used by tools like istanbul
coverage/
*.lcov

# nyc test coverage
.nyc_output

# Environment variables
.env
.env.local
.env.development.local
.env.test.local
.env.production.local

# IDE
.vscode/
.idea/
*.swp
*.swo
*~

# OS generated files
.DS_Store
.DS_Store?
._*
.Spotlight-V100
.Trashes
ehthumbs.db
Thumbs.db

# Logs
logs
*.log

# TypeScript cache
*.tsbuildinfo
EOF

# Create README
echo "📚 Creating README..."
cat > README.md << EOF
# $PROJECT_NAME

A modern Node.js TypeScript project with ESM support.

## Features

- 🚀 **TypeScript** with strict configuration
- 📦 **ESM** (ES Modules) support
- 🧪 **Vitest** for testing with coverage
- 🔍 **ESLint** for code linting
- 💅 **Prettier** for code formatting
- ⚡ **tsx** for fast development with hot reload

## Prerequisites

- Node.js 18+ (latest recommended)
- npm or yarn

## Quick Start

\`\`\`bash
# Install dependencies
npm install

# Run in development mode (with hot reload)
npm run dev

# Build the project
npm run build

# Run the built project
npm start

# Run tests
npm test

# Run tests with coverage
npm run test:coverage

# Lint code
npm run lint

# Fix linting issues
npm run lint:fix
\`\`\`

## Project Structure

\`\`\`
$PROJECT_NAME/
├── src/
│   ├── __tests__/
│   │   └── index.test.ts
│   ├── index.ts          # Main entry point
│   └── utils.ts          # Utility functions
├── dist/                 # Built output (generated)
├── coverage/            # Test coverage (generated)
├── package.json
├── tsconfig.json
├── vitest.config.ts
├── .eslintrc.json
├── .prettierrc
└── README.md
\`\`\`

## Scripts

- \`npm run dev\` - Start development server with hot reload
- \`npm run build\` - Build for production
- \`npm start\` - Run production build
- \`npm test\` - Run tests
- \`npm run test:coverage\` - Run tests with coverage report
- \`npm run lint\` - Check code style
- \`npm run lint:fix\` - Fix code style issues
- \`npm run type-check\` - Check TypeScript types without building
- \`npm run clean\` - Remove build artifacts

## Development

This project uses:
- **TypeScript** in strict mode with modern ES2022 target
- **ESM** modules (\`"type": "module"\` in package.json)
- **Vitest** for fast unit testing
- **ESLint** with TypeScript support
- **Prettier** for consistent formatting

## License

MIT
EOF

echo ""
echo "✅ Project setup complete!"
echo ""
echo "📁 Project created in: $(pwd)"
echo "🎯 Next steps:"
echo "   cd $PROJECT_NAME"
echo "   npm install"
echo "   npm run dev"
echo ""
echo "🚀 Happy coding!"

