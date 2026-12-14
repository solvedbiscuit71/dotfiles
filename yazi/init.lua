-- Tabs live at the right end of the cwd/header row instead of on their own
-- line below it. The stock tab-bar row is reused as a blank spacer between the
-- header and the panes, and the tabs are registered as a right-side header
-- child, so they share the current path's line and stay flush with the window
-- edge. A lone tab is hidden.
-- The status bar gets the same one-row gap above it.

local tab_starts, tab_width = {}, 0

-- Blank spacer row between the header and the panes
function Tabs.height() return 1 end
function Tabs:redraw() return {} end
function Tabs:click() end

local function tabs_line(header)
	-- One tab: the header path already says where you are
	if #cx.tabs < 2 then
		tab_starts, tab_width = {}, 0
		return ""
	end

	local style = Tabs:style()
	local inner, outer = th.tabs.sep_inner, th.tabs.sep_outer
	local idx, last = cx.tabs.idx, #cx.tabs
	local reset = ui.Style():bg("reset"):bg()

	-- Outer caps only where an inactive tab touches the group edge; next to
	-- the active tab they leave a stray dark semicircle at either end.
	local parts = {}
	if idx ~= 1 then
		parts[#parts + 1] = ui.Line(outer.open):fg(style.inactive:bg())
	end

	-- Keep at least half of the row for the path; truncate tab names otherwise
	local budget = math.max(1, math.floor(header._area.w / 2))
	local max = math.max(4, math.floor(budget / #cx.tabs))

	local starts, pos = {}, 0
	for i = 1, #cx.tabs do
		local name = ui.truncate(string.format(" %d %s ", i, cx.tabs[i].name), { max = max })
		local seg
		if i == idx then
			seg = ui.Line {
				ui.Span(inner.open):fg(style.active:bg()):bg(i == 1 and reset or style.inactive:bg()),
				ui.Span(name):style(style.active),
				ui.Span(inner.close):fg(style.active:bg()):bg(i == last and reset or style.inactive:bg()),
			}
		else
			seg = ui.Line(name):style(style.inactive)
		end
		starts[i] = pos
		pos = pos + seg:width()
		parts[#parts + 1] = seg
	end

	if idx ~= last then
		parts[#parts + 1] = ui.Line(outer.close):fg(style.inactive:bg())
		tab_width = pos + parts[#parts]:width()
	else
		tab_width = pos
	end
	tab_starts = starts
	return ui.Line(parts)
end

Header:children_add(tabs_line, 2000, Header.RIGHT)

-- Click a tab in the header to switch to it
function Header:click(event, up)
	if up or event.is_middle or #cx.tabs < 2 or event.y ~= self._area.y then
		return
	end

	local x = event.x - (self._area.x + self._area.w - tab_width)
	if x < 0 then
		return
	end

	for i = #cx.tabs, 1, -1 do
		if x >= tab_starts[i] then
			ya.emit("tab_switch", { i - 1 })
			return
		end
	end
end

-- Same blank spacer above the status bar: the status chunk gets two rows and
-- the bar is drawn in the last one, leaving the row above it empty.
function Root:layout()
	self._chunks = ui.Layout()
		:direction(ui.Layout.VERTICAL)
		:constraints({
			ui.Constraint.Length(1),
			ui.Constraint.Length(Tabs.height()),
			ui.Constraint.Fill(1),
			ui.Constraint.Length(2),
		})
		:split(self._area)
end

local status_new = Status.new
function Status:new(area, tab)
	area.y = area.y + area.h - 1
	area.h = 1
	return status_new(self, area, tab)
end
