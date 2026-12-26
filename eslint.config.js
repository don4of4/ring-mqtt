import globals from "globals";
import pluginJs from "@eslint/js";


export default [
  {
    languageOptions: {
      globals: globals.node
    }
  },
  pluginJs.configs.recommended,
  {
    rules: {
      "no-prototype-builtins": "off",
      // Two upstream throws in lib/ring-client/rest-client.js omit the cause; both log it first
      "preserve-caught-error": "off"
    }
  }
];