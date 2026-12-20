-- Java language server (installed with: brew install jdtls)
-- Neovim auto-loads this file because of vim.lsp.enable("jdtls") in init.lua.
return {
  cmd = { "jdtls" },
  filetypes = { "java" },
  root_markers = { "pom.xml", "build.gradle", "build.gradle.kts", "settings.gradle", ".git" },
  settings = {
    java = {
      signatureHelp = { enabled = true },
      contentProvider = { preferred = "fernflower" }, -- decompile library classes on "go to definition"
      completion = {
        favoriteStaticMembers = {
          "org.junit.jupiter.api.Assertions.*",
          "java.util.Objects.requireNonNull",
        },
      },
    },
  },
}
