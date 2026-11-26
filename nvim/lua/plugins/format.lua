return {
  {
    "stevearc/conform.nvim",
    event = { "BufWritePre" },
    cmd = { "ConformInfo" },
    keys = {
      -- Full-buffer format, for brand new files you actually want reformatted
      { "<leader>f", function() require("conform").format({ async = true }) end, desc = "Format Buffer" },
    },
    opts = {
      formatters_by_ft = {
        c = { "clang_format" },
        cpp = { "clang_format" },
        sh = { "shfmt" },
        cmake = { "cmake_format" },
      },
      formatters = {
        shfmt = { args = { "-i", "2" } },
        clang_format = {
          inherit = true,
          args = { "--style=file", "--fallback-style=LLVM", "--assume-filename=$FILENAME" },
        },
      },
      -- IMPORTANT: no format_on_save here. format_on_save only supports
      -- whole-buffer formatting; it can't drive range-only formatting.
      -- We do that ourselves below.
    },
    config = function(_, opts)
      require("conform").setup(opts)
 
      -- Compute the changed line ranges by diffing the CURRENT BUFFER
      -- CONTENT (not the file on disk) against the git-indexed version.
      -- This is what makes it see your latest, unsaved edits.
      local function get_changed_ranges(bufnr)
        local bufname = vim.api.nvim_buf_get_name(bufnr)
        if bufname == "" then return {} end
 
        local dir = vim.fn.fnamemodify(bufname, ":h")
        local root_out = vim.fn.systemlist({ "git", "-C", dir, "rev-parse", "--show-toplevel" })
        if vim.v.shell_error ~= 0 or #root_out == 0 then
          return {} -- not in a git repo
        end
        local root = root_out[1]
        local relpath = bufname:sub(#root + 2)
 
        -- Version currently in the index (staged, or HEAD if unstaged/clean)
        local old = vim.fn.system({ "git", "-C", root, "show", ":" .. relpath })
        if vim.v.shell_error ~= 0 then
          return {} -- untracked file, nothing to diff against yet
        end
 
        -- `git show` output ends with "\n"; splitting on it leaves a trailing
        -- "" that would become a phantom extra blank line in the old file and
        -- produce a bogus hunk at EOF on every save.
        local old_lines = vim.split(old, "\n", { plain = true })
        if old_lines[#old_lines] == "" then table.remove(old_lines) end
 
        local old_tmp = vim.fn.tempname()
        local new_tmp = vim.fn.tempname()
        vim.fn.writefile(old_lines, old_tmp)
        vim.fn.writefile(vim.api.nvim_buf_get_lines(bufnr, 0, -1, false), new_tmp)
 
        local diff = vim.fn.systemlist({ "git", "diff", "--no-index", "-U0", old_tmp, new_tmp })
        vim.fn.delete(old_tmp)
        vim.fn.delete(new_tmp)
 
        local line_count = vim.api.nvim_buf_line_count(bufnr)
        local ranges = {}
        for _, line in ipairs(diff) do
          local start, count = line:match("^@@ %-%d+,?%d* %+(%d+),?(%d*) @@")
          if start then
            start = tonumber(start)
            count = tonumber(count) or 1
            -- count == 0 is a pure deletion; treat it as the single line
            -- next to the deletion point (start can be 0 at top of file).
            local first = math.max(start, 1)
            local last = math.min(math.max(start + count - 1, first), line_count)
            if first <= line_count then
              local last_text = vim.api.nvim_buf_get_lines(bufnr, last - 1, last, false)[1] or ""
              table.insert(ranges, {
                start = { first, 0 },
                ["end"] = { last, #last_text },
              })
            end
          end
        end
        return ranges
      end
 
      -- Re-clamp a range against the buffer as it is RIGHT NOW. A previous
      -- format call may have shrunk the buffer.
      local function clamp(bufnr, range)
        local n = vim.api.nvim_buf_line_count(bufnr)
        if range.start[1] > n then return nil end
        if range["end"][1] > n then
          local text = vim.api.nvim_buf_get_lines(bufnr, n - 1, n, false)[1] or ""
          range["end"] = { n, #text }
        end
        return range
      end
 
      vim.api.nvim_create_autocmd("BufWritePre", {
        pattern = { "*.c", "*.h", "*.cpp", "*.hpp", "*.cc", "*.sh", "CMakeLists.txt", "*.cmake" },
        callback = function(args)
          local ranges = get_changed_ranges(args.buf)
          if #ranges == 0 then return end -- new/untracked file: don't touch it
 
          -- Bottom to top: formatting a lower range can change the line count,
          -- which would invalidate every range below it in the file if we went
          -- top to bottom. Going bottom-up leaves the earlier ranges valid.
          table.sort(ranges, function(a, b) return a.start[1] > b.start[1] end)
 
          for _, range in ipairs(ranges) do
            range = clamp(args.buf, range)
            if range then
              local ok, err = pcall(require("conform").format, {
                bufnr = args.buf,
                range = range,
                timeout_ms = 500,
                lsp_format = "never",
              })
              if not ok then
                vim.notify("conform range format failed: " .. tostring(err), vim.log.levels.WARN)
              end
            end
          end
        end,
      })
    end,
  },
  {
    "mfussenegger/nvim-lint",
    event = { "BufReadPost", "BufWritePost" },
    config = function()
      require("lint").linters_by_ft = {
        c = { "cppcheck" },
        cpp = { "cppcheck" },
        sh = { "shellcheck" },
      }

      vim.api.nvim_create_autocmd({ "BufWritePost" }, {
        callback = function()
          require("lint").try_lint()
        end,
      })
    end,
  },
}
