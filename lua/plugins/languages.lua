local function setup_java()
  local mason = vim.fn.stdpath("data") .. "/mason/packages"

  -- Every JDK installed under /usr/lib/jvm
  local jdks = {}
  for _, path in ipairs(vim.fn.glob("/usr/lib/jvm/java-*-openjdk", false, true)) do
    local version = tonumber(path:match("java%-(%d+)%-openjdk"))
    if version and vim.fn.executable(path .. "/bin/javac") == 1 then
      jdks[version] = path
    end
  end
  local runtimes = {}
  for version, path in pairs(jdks) do
    table.insert(runtimes, {
      name = version == 8 and "JavaSE-1.8" or ("JavaSE-" .. version),
      path = path,
      default = version == 17,
    })
  end
  -- JDK used to run the server itself (needs 21+)
  local server_jdk = jdks[25] or jdks[21] or jdks[27]
  local java = server_jdk and (server_jdk .. "/bin/java") or vim.fn.exepath("java")

  local file = vim.api.nvim_buf_get_name(0)
  local root = vim.fs.root(0, { "mvnw", "gradlew", "pom.xml", "build.gradle", "build.gradle.kts", ".git" })
    or vim.fs.dirname(file)
  local workspace = vim.fn.stdpath("cache") .. "/jdtls/" .. vim.fn.sha256(root):sub(1, 16)

  local bundles = vim.fn.glob(mason .. "/java-debug-adapter/extension/server/com.microsoft.java.debug.plugin-*.jar", false, true)
  for _, jar in ipairs(vim.fn.glob(mason .. "/java-test/extension/server/*.jar", false, true)) do
    if not jar:match("runner%-jar%-with%-dependencies") and not jar:match("jacocoagent") then
      table.insert(bundles, jar)
    end
  end

  local jdtls = require("jdtls")
  local cmd = { mason .. "/jdtls/bin/jdtls", "--java-executable", java, "-data", workspace }
  if vim.uv.fs_stat(mason .. "/jdtls/lombok.jar") then
    table.insert(cmd, "--jvm-arg=-javaagent:" .. mason .. "/jdtls/lombok.jar")
  end

  jdtls.start_or_attach({
    cmd = cmd,
    root_dir = root,
    capabilities = require("blink.cmp").get_lsp_capabilities(),
    settings = { java = { configuration = { runtimes = runtimes } } },
    init_options = { bundles = bundles },
    on_attach = function(_, bufnr)
      jdtls.setup_dap({ hotcodereplace = "auto" })
      local function map(lhs, rhs, desc, mode)
        vim.keymap.set(mode or "n", lhs, rhs, { buffer = bufnr, desc = desc })
      end
      map("<leader>jo", jdtls.organize_imports, "Organize imports")
      map("<leader>jv", jdtls.extract_variable, "Extract variable")
      map("<leader>jc", jdtls.extract_constant, "Extract constant")
      map("<leader>jm", function()
        jdtls.extract_method(true)
      end, "Extract method", "x")
      map("<leader>tr", jdtls.test_nearest_method, "Test nearest method")
      map("<leader>tf", jdtls.test_class, "Test class")
    end,
  })
end

return {
  {
    "mfussenegger/nvim-jdtls",
    ft = "java",
    dependencies = { "mfussenegger/nvim-dap", "saghen/blink.cmp" },
    config = function()
      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("user_jdtls", { clear = true }),
        pattern = "java",
        callback = setup_java,
      })
      if vim.bo.filetype == "java" then
        setup_java()
      end
    end,
  },
  {
    "mrcjkb/rustaceanvim",
    version = "*",
    lazy = false, -- the plugin lazy-loads itself
    dependencies = { "saghen/blink.cmp" },
  },
}
