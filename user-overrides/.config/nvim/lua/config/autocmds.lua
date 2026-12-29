-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
--
-- Add any additional autocmds here
-- with `vim.api.nvim_create_autocmd`
--
-- Or remove existing autocmds by their group name (which is prefixed with `lazyvim_` for the defaults)
-- e.g. vim.api.nvim_del_augroup_by_name("lazyvim_wrap_spell")
--
vim.api.nvim_create_autocmd("ColorScheme", {
  callback = function()
    -- =====================
    -- CORE UI (TRANSPARENT)
    -- =====================
    vim.api.nvim_set_hl(0, "Normal", { fg = "#cdd6f4", bg = "NONE" })
    vim.api.nvim_set_hl(0, "NormalNC", { fg = "#cdd6f4", bg = "NONE" })
    vim.api.nvim_set_hl(0, "NormalFloat", { fg = "#cdd6f4", bg = "NONE" })

    -- Comments (soft, readable)
    vim.api.nvim_set_hl(0, "Comment", {
      fg = "#7f849c",
      italic = true,
    })

    -- =====================
    -- JAVA SYNTAX COLORS
    -- =====================

    -- 🔴 Keywords (KEEP RED)
    local red = "#e64553"
    vim.api.nvim_set_hl(0, "@keyword.java", { fg = red, bold = true })
    vim.api.nvim_set_hl(0, "@keyword.modifier.java", { fg = red, bold = true })
    vim.api.nvim_set_hl(0, "@keyword.type.java", { fg = red, bold = true })
    vim.api.nvim_set_hl(0, "@keyword.declaration.java", { fg = red, bold = true })

    -- 🩵 Data types (int, String, boolean)
    local cyan = "#89dceb"
    vim.api.nvim_set_hl(0, "@type.java", { fg = cyan })
    vim.api.nvim_set_hl(0, "@type.builtin.java", { fg = cyan })

    -- 🟦 Functions / methods
    local blue = "#74c7ec"
    vim.api.nvim_set_hl(0, "@function.java", { fg = blue })
    vim.api.nvim_set_hl(0, "@method.java", { fg = blue })

    -- 🟪 Classes / interfaces
    local purple = "#cba6f7"
    vim.api.nvim_set_hl(0, "@type.definition.java", { fg = purple, bold = true })
    vim.api.nvim_set_hl(0, "@constructor.java", { fg = purple })

    -- 🟨 Constants / enums
    local yellow = "#f9e2af"
    vim.api.nvim_set_hl(0, "@constant.java", { fg = yellow })
    vim.api.nvim_set_hl(0, "@constant.builtin.java", { fg = yellow })
  end,
})
