--- @sync entry
-- `r` restores the selected (or hovered) items when inside the trash, where
-- rename is inert on `trash://` URLs, and falls back to the stock rename
-- everywhere else. `E` empties the trash. Both ask before acting.

local M = {}

local function notify(action, err)
	ya.notify {
		title = "Trash",
		content = string.format("Failed to %s: %s", action, err),
		level = "error",
		timeout = 10,
	}
end

local function in_trash()
	local hovered = cx.active.current.hovered
	if hovered then
		return hovered.url.spec.scheme == "trash"
	end
	return cx.active.current.cwd.spec.scheme == "trash"
end

-- A trash URL is `trash://<entry-key>/<relative path>`: the entry key lives in
-- the domain of the top-level URL.
local function top(url)
	while url.parent and url.parent.name do
		url = url.parent
	end
	return url.name and url or nil
end

local function entry(url)
	local root = top(url)
	if not root then
		return nil, "not a trash entry"
	end
	return fs.trash.entry {
		top = root.spec.domain,
		rel = url:strip_prefix(root) or Path.os(""),
	}
end

local function restore(urls)
	local confirmed = ya.confirm {
		pos = { "center", w = 60, h = 10 },
		title = ui.Line(string.format("Restore %d selected file(s)?", #urls)):style(th.confirm.title),
		body = ui.Text("Items will be moved back to their original locations."),
	}
	if not confirmed then
		return
	end

	local changed, failed, first = false, 0, nil
	for _, url in ipairs(urls) do
		local ent, err = entry(Url(url))
		local ok = false
		if ent then
			ok, err = fs.trash.restore { ent }
		end
		if ok then
			changed = true
		else
			failed, first = failed + 1, first or err or "unknown error"
		end
	end

	if changed then
		ya.emit("refresh", {})
	end
	if failed ~= 0 then
		notify("restore", string.format("%d item(s) could not be restored: %s", failed, first))
	end
end

local function empty()
	local confirmed = ya.confirm {
		pos = { "center", w = 60, h = 10 },
		title = ui.Line("Empty trash?"):style(th.confirm.title),
		body = ui.Text("All items in the trash will be permanently deleted."),
	}
	if not confirmed then
		return
	end

	local ok, err = fs.trash.empty()
	if ok then
		ya.emit("refresh", {})
	else
		notify("empty", err)
	end
end

function M:entry(job)
	if job.args[1] == "empty" then
		ya.async(empty)
	elseif in_trash() then
		-- Snapshot the URLs as strings: the `cx` file userdata is destructed
		-- before the async block runs.
		local urls = {}
		for _, f in pairs(cx.active.selected) do
			urls[#urls + 1] = tostring(f.url)
		end
		if #urls == 0 then
			local hovered = cx.active.current.hovered
			if not hovered then
				return
			end
			urls[1] = tostring(hovered.url)
		end
		ya.async(function() restore(urls) end)
	else
		ya.emit("rename", { cursor = "before_ext" })
	end
end

return M
