return {
  "nickjvandyke/opencode.nvim",
  -- Defaults to "main", supporting OpenCode v2.
  -- Uncomment to pull the latest stable release, supporting OpenCode v1.
  -- version = "*",
  config = function()
    local Promise = require("opencode.promise")
    local Server = require("opencode.server")
    local resolve_session = Server.resolve_session
    local session_window_open = false

    local function open_session_window(session_id)
      if session_window_open then
        return
      end

      session_window_open = true
      vim.schedule(function()
        vim.cmd("vnew")
        local working_dir = vim.fn.getcwd()
        local job_id = vim.fn.termopen({ "opencode", "--session", session_id, working_dir }, {
          cwd = working_dir,
          on_exit = function()
            session_window_open = false
          end,
        })
        if job_id <= 0 then
          session_window_open = false
          vim.notify("Failed to open OpenCode session window", vim.log.levels.ERROR)
          return
        end
        vim.cmd("startinsert")
      end)
    end

    -- Keep the default "reuse the newest session" behavior, but create one
    -- automatically when this project has no session yet.
    Server.resolve_session = function(self)
      return resolve_session(self)
        :next(function(existing_session)
          open_session_window(existing_session.id)
          return Promise.resolve(existing_session)
        end)
        :catch(function(err)
          if not tostring(err):match("^No OpenCode session found") then
            return Promise.reject(err)
          end

          local working_dir = vim.fn.getcwd()
          return self:request("/api/session", "POST", {
            title = "Neovim: " .. (vim.fn.fnamemodify(working_dir, ":t") or "session"),
            location = { directory = working_dir },
            model = {
              providerID = "openai",
              id = "gpt-5.6-luna",
              variant = "high",
            },
          }):next(function(response)
            if response and response.data and response.data.id then
              open_session_window(response.data.id)
              return Promise.resolve(response.data)
            end
            return Promise.reject("OpenCode returned an invalid new session")
          end)
        end)
    end

    ---@type opencode.Opts
    vim.g.opencode_opts = {
      -- Your configuration, if any; goto definition on the type for details
    }

    -- Recommended/example keymaps
    vim.keymap.set({ "n", "x" }, "<C-a>", function()
      require("opencode").ask("@this: ")
    end, { desc = "Ask OpenCode…" })
    vim.keymap.set({ "n", "x" }, "<C-x>", function()
      require("opencode").select()
    end, { desc = "Select OpenCode…" })
    vim.keymap.set({ "n", "x" }, "go", function()
      return require("opencode").operator("@this")
    end, { desc = "Send range to OpenCode", expr = true })
    vim.keymap.set({ "n" }, "goo", function()
      return require("opencode").operator("@this") .. "_"
    end, { desc = "Send line to OpenCode", expr = true })
  end,
}
