-- check code against the same JDK that `java` runs (jdtls itself runs on brew's openjdk)
local runtimes = {}
local home = vim.trim(vim.fn.system({ "/usr/libexec/java_home" }))
local release = io.open(home .. "/release")
if vim.v.shell_error == 0 and release then
  local major = release:read("*a"):match('JAVA_VERSION="(%d+)')
  release:close()
  if major then
    runtimes = { { name = "JavaSE-" .. major, path = home, default = true } }
  end
end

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
      configuration = { runtimes = runtimes },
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
