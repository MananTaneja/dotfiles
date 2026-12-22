-- Mason
require("mason").setup()
require("mason-lspconfig").setup({
  ensure_installed = { "gopls", "vtsls", "marksman" },
  automatic_enable = false,
})

-- LSP servers
vim.lsp.config("gopls", {
  settings = {
    gopls = {
      usePlaceholders = true,
      completeUnimported = true,
      staticcheck = true,
      analyses = {
        nilness = true,
        unusedparams = true,
        unusedwrite = true,
        useany = true,
      },
      hints = {
        assignVariableTypes = true,
        compositeLiteralFields = true,
        compositeLiteralTypes = true,
        constantValues = true,
        functionTypeParameters = true,
        parameterNames = true,
        rangeVariableTypes = true,
      },
    },
  },
})

local ts_settings = {
  updateImportsOnFileMove = { enabled = "always" },
  suggest = { completeFunctionCalls = true },
  inlayHints = {
    enumMemberValues = { enabled = true },
    functionLikeReturnTypes = { enabled = true },
    parameterNames = { enabled = "literals" },
    parameterTypes = { enabled = true },
    propertyDeclarationTypes = { enabled = true },
    variableTypes = { enabled = false },
  },
}

vim.lsp.config("vtsls", {
  settings = {
    complete_function_calls = true,
    vtsls = {
      enableMoveToFileCodeAction = true,
      autoUseWorkspaceTsdk = true,
    },
    typescript = ts_settings,
    javascript = ts_settings,
  },
})

vim.lsp.enable({ "gopls", "vtsls", "marksman" })

-- Blink completion (manual popup only; no snippets)
require("blink.cmp").setup({
  keymap = {
    preset = "default",
    ["<Tab>"] = { "select_and_accept", "fallback" },
    ["<S-Tab>"] = { "select_prev", "fallback" },
    ["<CR>"] = false,
  },
  appearance = { nerd_font_variant = "mono" },
  completion = {
    menu = {
      auto_show = false,
    },
    trigger = {
      show_on_keyword = false,
      show_on_trigger_character = false,
      show_on_insert = false,
      show_on_backspace = false,
      show_on_backspace_in_keyword = false,
      show_on_backspace_after_accept = false,
      show_on_backspace_after_insert_enter = false,
      show_on_accept_on_trigger_character = false,
      show_on_insert_on_trigger_character = false,
    },
    documentation = {
      auto_show = true,
      auto_show_delay_ms = 200,
    },
  },
  sources = { default = { "lsp", "path", "buffer" } },
})

-- Diagnostics
vim.diagnostic.config({
  virtual_text = true,
  signs = true,
  underline = true,
  update_in_insert = false,
  severity_sort = true,
  float = { border = "rounded", source = true },
})

-- LSP keymaps
local pickers = require("config.pickers")
vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("ConfigLspAttach", { clear = true }),
  callback = function(ev)
    local function lsp_map(mode, lhs, rhs, desc)
      vim.keymap.set(mode, lhs, rhs, { buffer = ev.buf, desc = desc })
    end

    lsp_map("n", "gd", function()
      pickers.telescope("lsp_definitions", { reuse_win = true })
    end, "Goto Definition")
    lsp_map("n", "gD", vim.lsp.buf.declaration, "Goto Declaration")
    lsp_map("n", "gr", function()
      pickers.telescope("lsp_references")
    end, "References")
    lsp_map("n", "gI", function()
      pickers.telescope("lsp_implementations")
    end, "Goto Implementation")
    lsp_map("n", "gy", function()
      pickers.telescope("lsp_type_definitions")
    end, "Goto Type Definition")
    lsp_map("n", "K", vim.lsp.buf.hover, "Hover")

    -- Telescope LSP pickers (both the `gr*` LSP defaults and <leader>gr*)
    lsp_map("n", "grr", function()
      pickers.telescope("lsp_references")
    end, "References")
    lsp_map("n", "gri", function()
      pickers.telescope("lsp_implementations")
    end, "Implementations")
    lsp_map("n", "grt", function()
      pickers.telescope("lsp_type_definitions")
    end, "Type Definitions")
    lsp_map("n", "grd", function()
      pickers.telescope("lsp_definitions")
    end, "Definitions")
    lsp_map("n", "grD", vim.lsp.buf.declaration, "Declaration")
    lsp_map("n", "grn", vim.lsp.buf.rename, "Rename")
    lsp_map({ "n", "x" }, "gra", vim.lsp.buf.code_action, "Code Action")

    lsp_map("n", "<leader>grr", function()
      pickers.telescope("lsp_references")
    end, "References")
    lsp_map("n", "<leader>gri", function()
      pickers.telescope("lsp_implementations")
    end, "Implementations")
    lsp_map("n", "<leader>grt", function()
      pickers.telescope("lsp_type_definitions")
    end, "Type Definitions")
    lsp_map("n", "<leader>grd", function()
      pickers.telescope("lsp_definitions")
    end, "Definitions")
    lsp_map("n", "<leader>grD", vim.lsp.buf.declaration, "Declaration")

    lsp_map("n", "<leader>grn", vim.lsp.buf.rename, "Rename")
    lsp_map({ "n", "x" }, "<leader>gra", vim.lsp.buf.code_action, "Code Action")
    lsp_map({ "n", "x" }, "<leader>ca", vim.lsp.buf.code_action, "Code Action")
    lsp_map("n", "<leader>cr", vim.lsp.buf.rename, "Rename")
    lsp_map("n", "<leader>cf", function()
      vim.lsp.buf.format({ async = true })
    end, "Format")
    lsp_map("n", "<leader>cd", vim.diagnostic.open_float, "Line Diagnostics")
    lsp_map("n", "[d", function()
      vim.diagnostic.jump({ count = -1, float = true })
    end, "Prev Diagnostic")
    lsp_map("n", "]d", function()
      vim.diagnostic.jump({ count = 1, float = true })
    end, "Next Diagnostic")
  end,
})
