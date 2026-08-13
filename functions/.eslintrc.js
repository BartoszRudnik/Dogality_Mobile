module.exports = {
  root: true,
  env: {
    es6: true,
    node: true,
  },
  extends: [
    "eslint:recommended",
    "plugin:import/errors",
    "plugin:import/warnings",
    "plugin:import/typescript",
    "google",
    "plugin:@typescript-eslint/recommended",
  ],
  parser: "@typescript-eslint/parser",
  parserOptions: {
    project: ["tsconfig.json", "tsconfig.dev.json"],
    sourceType: "module",
  },
  ignorePatterns: [
    "/lib/**/*", // Ignore built files.
    "/generated/**/*", // Ignore generated files.
    "/scripts/**/*.js", // Node migration scripts are tested with node:test.
  ],
  plugins: [
    "@typescript-eslint",
    "import",
  ],
  rules: {
    "quotes": ["error", "double"],
    "import/no-unresolved": 0,
    "indent": ["error", 2],
    // TypeScript already documents argument and return shapes. Requiring JSDoc
    // types duplicates that source of truth and made the legacy entrypoint
    // impossible to lint incrementally.
    "require-jsdoc": "off",
    "valid-jsdoc": "off",
    // Prompts and Firestore field paths are clearer when kept intact.
    "max-len": "off",
    // Intentional retry and pagination loops use explicit break conditions.
    "no-constant-condition": ["error", {"checkLoops": false}],
  },
};
