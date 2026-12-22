return {
  cmd = { "jdtls" },
  filetypes = { "java" },
  -- fall back to the file's folder so loose files get full LSP support
  root_dir = function(buf, on_dir)
    local markers = { "pom.xml", "build.gradle", "build.gradle.kts", "settings.gradle", ".git" }
    on_dir(vim.fs.root(buf, markers) or vim.fs.dirname(vim.api.nvim_buf_get_name(buf)))
  end,
  settings = {
    java = {
      signatureHelp = { enabled = true },
      contentProvider = { preferred = "fernflower" },
      completion = {
        favoriteStaticMembers = {
          "org.junit.jupiter.api.Assertions.*",
          "java.util.Objects.requireNonNull",
        },
      },
    },
  },
}
