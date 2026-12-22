-- Java language server (installed with: brew install jdtls)
-- Neovim auto-loads this file because of vim.lsp.enable("jdtls") in init.lua.
return {
  cmd = { "jdtls" },
  filetypes = { "java" },
  -- Project root = nearest build file / .git. For loose files (no project),
  -- use the file's own folder so you still get full completion and errors.
  root_dir = function(buf, on_dir)
    local markers = { "pom.xml", "build.gradle", "build.gradle.kts", "settings.gradle", ".git" }
    on_dir(vim.fs.root(buf, markers) or vim.fs.dirname(vim.api.nvim_buf_get_name(buf)))
  end,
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
