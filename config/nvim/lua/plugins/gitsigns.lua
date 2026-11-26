-- Adds git related signs to the gutter, as well as utilities for managing changes
return {
	{
		"lewis6991/gitsigns.nvim",
		opts = {
			signs = {
				add = { text = "+" },
				change = { text = "~" },
				delete = { text = "_" },
				topdelete = { text = "‾" },
				changedelete = { text = "~" },
			},
			signs_staged = {
				add = { text = "+" },
				change = { text = "~" },
				delete = { text = "_" },
				topdelete = { text = "‾" },
				changedelete = { text = "~" },
			},
			blame_formatter = function(name, info, context)
				local core = require("colorscheme.colors")
				local colors = core.get_colors()
				vim.api.nvim_set_hl(0, context.hash_hl_group, {
					fg = colors.color5,
				})

				return {
					{ info.abbrev_sha, context.hash_hl_group },
					{ "  " .. info.author, "Comment" },
					{
						"  " .. os.date("%Y-%m-%d", info.author_time),
						"Comment",
					},
					{ "  " .. info.summary, "Normal" },
				}
			end,
		},
	},
	{
		"sindrets/diffview.nvim",
		dependencies = {
			"nvim-lua/plenary.nvim",
			"nvim-mini/mini.icons",
		},
		config = function()
			require("mini.icons").setup()
			MiniIcons.mock_nvim_web_devicons()
			local actions = require("diffview.actions")
			require("diffview").setup({
				enhanced_diff_hl = true,
				keymaps = {
					view = {
						["<leader>e"] = false,
						["<leader>b"] = false,
						{ "n", "<leader>ge", actions.focus_files, { desc = "focus files" } },
						{ "n", "<leader>gb", actions.toggle_files, { desc = "toggle filetree" } },
						{ "n", "q", actions.close },
					},
					file_panel = {
						["<leader>e"] = false,
						["<leader>b"] = false,
						{ "n", "<leader>ge", actions.focus_files },
						{ "n", "<leader>gb", actions.toggle_files },
						{ "n", "q", "<CMD>DiffviewClose<CR>", { desc = "Close Diffview" } },
					},
				},
				view = {
					default = {
						layout = "diff2_horizontal",
					},
					merge_tool = {
						layout = "diff3_mixed",
					},
					file_history = {
						layout = "diff2_horizontal",
					},
				},
			})
		end,
	},
}
