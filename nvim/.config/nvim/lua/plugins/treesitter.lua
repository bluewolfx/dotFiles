return {
	{
		"nvim-treesitter/nvim-treesitter",
		build = ":TSUpdate",
		branch = "main",
		lazy = false,
		config = function()
			-- main branch: setup() no longer takes ensure_installed/auto_install
			require("nvim-treesitter").install({ "c", "lua", "vim", "vimdoc", "query", "markdown", "markdown_inline" })
			-- The new nvim-treesitter main branch no longer auto-attaches highlights.
			-- Use neovim's built-in treesitter API to attach on every FileType event.
			vim.api.nvim_create_autocmd("FileType", {
				callback = function(ev)
					pcall(vim.treesitter.start, ev.buf)
				end,
			})
		end,
	},
}
