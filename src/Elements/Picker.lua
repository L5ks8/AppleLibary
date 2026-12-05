--!nocheck
-- Elements/Picker.lua: Monochrome macOS Compact, Inline & Wheels Picker (Date, Time, DateTime, Multi-Column) with native Toggle

local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")
local TextService = game:GetService("TextService")
local UserInputService = game:GetService("UserInputService")

local InstanceUtil = require("Utils/Instance")
local Icons = require("Utils/Icons")
local Pointer = require("Utils/Pointer")
local Themes = require("Themes/Themes")
local GlassSurface = require("Glass/GlassSurface")
local Spring = require("Motion/Spring")
local Signal = require("Core/Signal")

local Picker = {}
Picker.__index = Picker

local MONTH_NAMES = {
	"January", "February", "March", "April", "May", "June",
	"July", "August", "September", "October", "November", "December",
}
local SHORT_MONTHS = {
	"Jan", "Feb", "Mar", "Apr", "May", "Jun",
	"Jul", "Aug", "Sep", "Oct", "Nov", "Dec",
}
local WEEKDAYS = { "SUN", "MON", "TUE", "WED", "THU", "FRI", "SAT" }
local SAKAMOTO_T = { 0, 3, 2, 5, 0, 3, 5, 1, 4, 6, 2, 4 }

local function daysInMonth(year, month)
	if month == 2 then
		local leap = (year % 4 == 0 and year % 100 ~= 0) or (year % 400 == 0)
		return leap and 29 or 28
	end
	if month == 4 or month == 6 or month == 9 or month == 11 then
		return 30
	end
	return 31
end

local function weekdayOf(year, month, day)
	local y = year
	if month < 3 then
		y -= 1
	end
	return (y + math.floor(y / 4) - math.floor(y / 100) + math.floor(y / 400) + SAKAMOTO_T[month] + day) % 7
end

local function cloneArray(src)
	local out = {}
	for i, v in ipairs(src) do
		out[i] = v
	end
	return out
end

local function shallowCopyDict(src)
	local out = {}
	for k, v in pairs(src) do
		out[k] = v
	end
	return out
end

function Picker.New(section, cfg, flag)
	cfg = cfg or {}
	local title = tostring(cfg.Title or cfg.Name or "Picker")
	local desc = cfg.Description and tostring(cfg.Description) or nil
	local hasDesc = desc ~= nil and desc ~= ""

	local style = cfg.Style or "Compact" -- "Compact" | "Inline" | "Wheels"
	local mode = cfg.Mode
	if not mode then
		if type(cfg.Columns) == "table" or type(cfg.Options) == "table" or type(cfg.Values) == "table" then
			mode = "Columns"
		elseif style == "Wheels" then
			mode = "Time"
		else
			mode = "Date"
		end
	end
	if mode == "Options" then
		mode = "Columns"
	end

	local withToggle = cfg.WithToggle == true or cfg.Toggle ~= nil
	local initialEnabled = true
	local toggleCallback = cfg.OnToggle
	if type(cfg.Toggle) == "table" then
		if cfg.Toggle.Default ~= nil then
			initialEnabled = cfg.Toggle.Default == true
		end
		if type(cfg.Toggle.Callback) == "function" then
			toggleCallback = cfg.Toggle.Callback
		end
	elseif type(cfg.Toggle) == "boolean" then
		initialEnabled = cfg.Toggle
	elseif cfg.ToggleDefault ~= nil then
		initialEnabled = cfg.ToggleDefault == true
	end

	local showValueInHeader = cfg.ShowValue
	if showValueInHeader == nil then
		showValueInHeader = (not withToggle)
	end

	local use24h = cfg.Use24Hour == true

	local nowDate = os.date("*t")
	local defaultDate = {
		Year = tonumber(cfg.Default and cfg.Default.Year) or tonumber(cfg.Year) or (nowDate and nowDate.year or 2025),
		Month = tonumber(cfg.Default and cfg.Default.Month) or tonumber(cfg.Month) or (nowDate and nowDate.month or 4),
		Day = tonumber(cfg.Default and cfg.Default.Day) or tonumber(cfg.Day) or (nowDate and nowDate.day or 1),
	}
	defaultDate.Month = math.clamp(defaultDate.Month, 1, 12)
	defaultDate.Day = math.clamp(defaultDate.Day, 1, daysInMonth(defaultDate.Year, defaultDate.Month))

	local defaultTime = {
		Hour = tonumber(cfg.Default and cfg.Default.Hour) or tonumber(cfg.Hour) or (use24h and 20 or 8),
		Minute = tonumber(cfg.Default and cfg.Default.Minute) or tonumber(cfg.Minute) or 0,
		Period = tostring((cfg.Default and cfg.Default.Period) or cfg.Period or "PM"),
	}
	if not use24h then
		defaultTime.Hour = math.clamp(defaultTime.Hour, 1, 12)
		if defaultTime.Period ~= "AM" and defaultTime.Period ~= "PM" then
			defaultTime.Period = "PM"
		end
	else
		defaultTime.Hour = math.clamp(defaultTime.Hour, 0, 23)
	end
	defaultTime.Minute = math.clamp(defaultTime.Minute, 0, 59)

	local columnsSpec = {}
	if mode == "Columns" then
		if type(cfg.Columns) == "table" and type(cfg.Columns[1]) == "table" then
			for colIdx, colList in ipairs(cfg.Columns) do
				local clean = {}
				for j, item in ipairs(colList) do
					clean[j] = tostring(item)
				end
				columnsSpec[colIdx] = (#clean > 0) and clean or { "-" }
			end
		else
			local raw = cfg.Options or cfg.Values or { "Option 1", "Option 2", "Option 3" }
			local clean = {}
			for i, item in ipairs(raw) do
				clean[i] = tostring(item)
			end
			columnsSpec[1] = (#clean > 0) and clean or { "Option 1" }
		end
	elseif mode == "Time" then
		local hours = {}
		if use24h then
			for h = 0, 23 do
				table.insert(hours, string.format("%02d", h))
			end
		else
			for h = 1, 12 do
				table.insert(hours, tostring(h))
			end
		end
		local mins = {}
		local minStep = math.max(1, tonumber(cfg.MinuteStep) or 1)
		for m = 0, 59, minStep do
			table.insert(mins, string.format("%02d", m))
		end
		columnsSpec = { hours, mins }
		if not use24h then
			table.insert(columnsSpec, { "AM", "PM" })
		end
	elseif mode == "DateTime" then
		local months = cloneArray(SHORT_MONTHS)
		local days = {}
		for d = 1, 31 do
			days[d] = tostring(d)
		end
		local hours = {}
		for h = 1, 12 do
			hours[h] = tostring(h)
		end
		local mins = {}
		for m = 0, 59, 5 do
			table.insert(mins, string.format("%02d", m))
		end
		columnsSpec = { months, days, hours, mins, { "AM", "PM" } }
	end

	local selectedColIdx = {}
	if mode == "Time" then
		local hStr = use24h and string.format("%02d", defaultTime.Hour) or tostring(defaultTime.Hour)
		local mStr = string.format("%02d", defaultTime.Minute)
		selectedColIdx[1] = table.find(columnsSpec[1], hStr) or 1
		selectedColIdx[2] = table.find(columnsSpec[2], mStr) or 1
		if not use24h then
			selectedColIdx[3] = (defaultTime.Period == "AM") and 1 or 2
		end
	elseif mode == "Date" and style == "Wheels" then
		local years = {}
		local minY = tonumber(cfg.MinYear) or (defaultDate.Year - 10)
		local maxY = tonumber(cfg.MaxYear) or (defaultDate.Year + 10)
		for y = minY, maxY do
			table.insert(years, tostring(y))
		end
		local days = {}
		for d = 1, 31 do
			days[d] = tostring(d)
		end
		columnsSpec = { cloneArray(MONTH_NAMES), days, years }
		selectedColIdx[1] = defaultDate.Month
		selectedColIdx[2] = defaultDate.Day
		selectedColIdx[3] = table.find(years, tostring(defaultDate.Year)) or 1
	elseif mode == "DateTime" then
		selectedColIdx[1] = defaultDate.Month
		selectedColIdx[2] = defaultDate.Day
		selectedColIdx[3] = table.find(columnsSpec[3], tostring(defaultTime.Hour)) or 1
		selectedColIdx[4] = 1
		selectedColIdx[5] = (defaultTime.Period == "AM") and 1 or 2
	elseif mode == "Columns" then
		for cIdx, col in ipairs(columnsSpec) do
			local defVal = nil
			if type(cfg.Default) == "table" then
				defVal = cfg.Default[cIdx]
			elseif cIdx == 1 then
				defVal = cfg.Default
			end
			selectedColIdx[cIdx] = (defVal ~= nil and table.find(col, tostring(defVal))) or 1
		end
	end

	local viewYear = defaultDate.Year
	local viewMonth = defaultDate.Month
	local selDate = shallowCopyDict(defaultDate)

	local headerH = hasDesc and 48 or 38
	local bodyH = 0
	if style == "Inline" then
		bodyH = (mode == "Date") and 180 or 126
	elseif style == "Wheels" then
		bodyH = 126
	end

	local isExpanded = (style ~= "Compact") and (not withToggle or initialEnabled)
	local initialRowH = headerH + (isExpanded and (bodyH + 1) or 0)

	local row = InstanceUtil.Create("Frame", {
		Name = "Picker_" .. tostring(flag or title),
		Size = UDim2.new(1, 0, 0, initialRowH),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		ZIndex = 22,
	})

	local headerBar = InstanceUtil.Create("Frame", {
		Name = "PickerHeader",
		Size = UDim2.new(1, 0, 0, headerH),
		BackgroundTransparency = 1,
		ZIndex = 23,
		Parent = row,
	})
	InstanceUtil.AddPadding(headerBar, 7, 12, 7, 12)

	local rightTray = InstanceUtil.Create("Frame", {
		Name = "HeaderAccessories",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.new(0, 120, 1, 0),
		BackgroundTransparency = 1,
		ZIndex = 24,
		Parent = headerBar,
	})
	local rightLayout = InstanceUtil.AddListLayout(
		rightTray,
		8,
		Enum.FillDirection.Horizontal,
		Enum.SortOrder.LayoutOrder,
		Enum.HorizontalAlignment.Right,
		Enum.VerticalAlignment.Center
	)

	local titleLbl = InstanceUtil.Create("TextLabel", {
		Position = UDim2.new(0, 0, 0, hasDesc and 1 or 0),
		Size = UDim2.new(1, -110, 0, hasDesc and 18 or (headerH - 14)),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamMedium,
		Text = title,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 23,
		Parent = headerBar,
	})
	Themes.Bind(titleLbl, { TextColor3 = "TextPrimary" })

	local descLbl = nil
	if hasDesc then
		descLbl = InstanceUtil.Create("TextLabel", {
			Position = UDim2.new(0, 0, 0, 19),
			Size = UDim2.new(1, -110, 0, 14),
			BackgroundTransparency = 1,
			Font = Enum.Font.Gotham,
			Text = desc,
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 23,
			Parent = headerBar,
		})
		Themes.Bind(descLbl, { TextColor3 = "TextMuted" })
	end

	-- Native Monochrome macOS Value Pill (click to open Compact popover)
	local pillBtn = nil
	local pillLbl = nil
	if showValueInHeader or style == "Compact" then
		pillBtn = InstanceUtil.Create("TextButton", {
			Name = "ValuePillButton",
			Size = UDim2.new(0, 96, 0, 24),
			BorderSizePixel = 0,
			Text = "",
			AutoButtonColor = false,
			LayoutOrder = 10,
			ZIndex = 25,
			Parent = rightTray,
		})
		Pointer.Bind(pillBtn, function()
			if withToggle and not self.Enabled then
				return "Default"
			end
			return "PointingHand"
		end)
		InstanceUtil.AddCorner(pillBtn, 6)
		Themes.Bind(pillBtn, {
			BackgroundColor3 = "ValuePillBg",
			BackgroundTransparency = "ValuePillTransparency",
		})
		local pStroke = InstanceUtil.AddStroke(pillBtn, Color3.new(1, 1, 1), 1, 0.78)
		Themes.Bind(pStroke, { Color = "Hairline" })

		pillLbl = InstanceUtil.Create("TextLabel", {
			Size = UDim2.new(1, -14, 1, 0),
			Position = UDim2.new(0, 7, 0, 0),
			BackgroundTransparency = 1,
			Font = Enum.Font.GothamMedium,
			Text = "...",
			TextSize = 11.5,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 26,
			Parent = pillBtn,
		})
	end

	-- Exact match to AppleGlassUI Switch Toggle (macOS Blue #0A84FF)
	local swTrack, swThumb, swBtn
	if withToggle then
		swTrack = InstanceUtil.Create("Frame", {
			Name = "SwitchTrack",
			Size = UDim2.new(0, 38, 0, 22),
			BorderSizePixel = 0,
			LayoutOrder = 20,
			ZIndex = 25,
			Parent = rightTray,
		})
		InstanceUtil.AddCorner(swTrack, 11)
		local swStroke = InstanceUtil.AddStroke(swTrack, Color3.new(1, 1, 1), 1, 0.85)
		Themes.Bind(swStroke, { Color = "Hairline" })

		swThumb = InstanceUtil.Create("Frame", {
			Name = "SwitchThumb",
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 2, 0.5, 0),
			Size = UDim2.new(0, 18, 0, 18),
			BorderSizePixel = 0,
			ZIndex = 26,
			Parent = swTrack,
		})
		InstanceUtil.AddCorner(swThumb, 9)
		InstanceUtil.AddStroke(swThumb, Color3.new(0, 0, 0), 1, 0.88)

		swBtn = InstanceUtil.Create("TextButton", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			Text = "",
			AutoButtonColor = false,
			ZIndex = 27,
			Parent = swTrack,
		})
		Pointer.Bind(swBtn, "PointingHand")
	end

	local changedSignal = Signal.new()
	local toggledSignal = Signal.new()

	local self = setmetatable({
		Flag = flag,
		Style = style,
		Mode = mode,
		WithToggle = withToggle,
		Enabled = initialEnabled,
		IsOpen = false,
		Value = nil,
		Callback = cfg.Callback,
		ToggleCallback = toggleCallback,
		Changed = changedSignal,
		Toggled = toggledSignal,
		Instance = row,
	}, Picker)

	local function buildFormattedAndValue()
		if mode == "Date" and style ~= "Wheels" then
			local mName = MONTH_NAMES[selDate.Month] or "January"
			local fmt = string.format("%s %d, %d", mName, selDate.Day, selDate.Year)
			return fmt, {
				Year = selDate.Year,
				Month = selDate.Month,
				Day = selDate.Day,
				Formatted = fmt,
				Enabled = self.Enabled,
			}
		elseif mode == "Date" and style == "Wheels" then
			local mIdx = selectedColIdx[1] or 1
			local dIdx = selectedColIdx[2] or 1
			local yVal = tonumber(columnsSpec[3] and columnsSpec[3][selectedColIdx[3] or 1]) or selDate.Year
			dIdx = math.clamp(dIdx, 1, daysInMonth(yVal, mIdx))
			local fmt = string.format("%s %d, %d", MONTH_NAMES[mIdx] or "April", dIdx, yVal)
			return fmt, {
				Year = yVal,
				Month = mIdx,
				Day = dIdx,
				Formatted = fmt,
				Enabled = self.Enabled,
			}
		elseif mode == "Time" then
			local hStr = columnsSpec[1][selectedColIdx[1] or 1] or "8"
			local mStr = columnsSpec[2][selectedColIdx[2] or 1] or "00"
			local pStr = (not use24h and columnsSpec[3]) and (columnsSpec[3][selectedColIdx[3] or 1] or "PM") or ""
			local fmt = use24h and string.format("%s:%s", hStr, mStr) or string.format("%s:%s %s", hStr, mStr, pStr)
			return fmt, {
				Hour = tonumber(hStr) or 8,
				Minute = tonumber(mStr) or 0,
				Period = pStr ~= "" and pStr or nil,
				Formatted = fmt,
				Enabled = self.Enabled,
			}
		elseif mode == "DateTime" then
			local mStr = columnsSpec[1][selectedColIdx[1] or 1] or "Apr"
			local dStr = columnsSpec[2][selectedColIdx[2] or 1] or "1"
			local hStr = columnsSpec[3][selectedColIdx[3] or 1] or "8"
			local minStr = columnsSpec[4][selectedColIdx[4] or 1] or "00"
			local pStr = columnsSpec[5][selectedColIdx[5] or 1] or "PM"
			local fmt = string.format("%s %s, %s:%s %s", mStr, dStr, hStr, minStr, pStr)
			return fmt, {
				Month = selectedColIdx[1] or 1,
				Day = tonumber(dStr) or 1,
				Hour = tonumber(hStr) or 8,
				Minute = tonumber(minStr) or 0,
				Period = pStr,
				Formatted = fmt,
				Enabled = self.Enabled,
			}
		elseif #columnsSpec == 1 then
			local v = columnsSpec[1][selectedColIdx[1] or 1] or ""
			return v, v
		else
			local arr = {}
			for i, col in ipairs(columnsSpec) do
				arr[i] = col[selectedColIdx[i] or 1] or ""
			end
			local fmt = table.concat(arr, " · ")
			return fmt, arr
		end
	end

	local function syncHeaderSizes(formatted)
		if pillBtn and pillLbl then
			pillLbl.Text = formatted
			local headerW = headerBar.AbsoluteSize.X
			local maxPillW = (headerW > 40) and math.clamp(math.floor(headerW * 0.54), 64, 150) or 126
			local bounds = TextService:GetTextSize(formatted, 11.5, Enum.Font.GothamMedium, Vector2.new(220, 24))
			local pw = math.clamp(math.ceil(bounds.X) + 18, 56, maxPillW)
			pillBtn.Size = UDim2.new(0, pw, 0, 24)
		end
		local w = math.max(38, math.ceil(rightLayout.AbsoluteContentSize.X))
		rightTray.Size = UDim2.new(0, w, 1, 0)
		local cut = -(w + 12)
		titleLbl.Size = UDim2.new(1, cut, 0, hasDesc and 18 or (headerH - 14))
		if descLbl then
			descLbl.Size = UDim2.new(1, cut, 0, 14)
		end
	end

	local renderBodyFn = nil
	local closePopoverFn = nil

	local function refreshVisuals(animate)
		local theme = Themes.Get()
		local fmt, val = buildFormattedAndValue()
		self.Value = val
		syncHeaderSizes(fmt)

		if pillLbl then
			pillLbl.TextColor3 = self.Enabled and theme.TextPrimary or theme.TextMuted
		end

		if swTrack and swThumb then
			local targetBg = self.Enabled and theme.ToggleOnBg or theme.ToggleOffBg
			local targetThumb = self.Enabled and theme.ToggleThumbOn or theme.ToggleThumbOff
			local targetPos = self.Enabled and UDim2.new(0, 18, 0.5, 0) or UDim2.new(0, 2, 0.5, 0)
			if animate then
				Spring.Tween(swTrack, { BackgroundColor3 = targetBg }, "Snappy")
				Spring.Tween(swThumb, { Position = targetPos, BackgroundColor3 = targetThumb }, "Bouncy")
			else
				swTrack.BackgroundColor3 = targetBg
				swThumb.BackgroundColor3 = targetThumb
				swThumb.Position = targetPos
			end
		end

		if renderBodyFn then
			renderBodyFn()
		end
	end

	local function emitChange()
		local fmt, val = buildFormattedAndValue()
		self.Value = val
		refreshVisuals(false)
		changedSignal:Fire(val, fmt)
		if type(self.Callback) == "function" then
			task.spawn(self.Callback, val, fmt)
		end
	end

	local function bindScrollLock(targetFrame)
		local win = section.Window
		if not win then return end
		local trove = win.Trove
		local lockedHere = false
		local function setLocked(lock)
			if lockedHere == lock then return end
			lockedHere = lock
			if lock then
				win:PushScrollLock(targetFrame)
			else
				win:PopScrollLock(targetFrame)
			end
		end
		trove:Connect(targetFrame.MouseEnter, function()
			setLocked(true)
		end)
		trove:Connect(targetFrame.MouseLeave, function()
			setLocked(false)
		end)
		trove:Connect(targetFrame.Destroying, function()
			setLocked(false)
		end)
		trove:Add(function()
			setLocked(false)
		end)
	end

	-- Shared builder: Monochrome Compact Calendar Grid
	local function buildCalendarBody(parent, zBase, isPopover)
		local bodyParent = parent
		if isPopover then
			local _, calContent = InstanceUtil.CreateWheelSink(parent, zBase, "CalendarWheelSink")
			bodyParent = calContent
			zBase = zBase + 2
		end
		local wrap = InstanceUtil.Create("Frame", {
			Name = "CalendarBody",
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, 0),
			Size = UDim2.new(1, 0, 0, 180),
			BackgroundTransparency = 1,
			ZIndex = zBase,
			Parent = bodyParent,
		})
		if not isPopover then
			InstanceUtil.Create("UISizeConstraint", {
				MaxSize = Vector2.new(260, 180),
				Parent = wrap,
			})
		end
		InstanceUtil.AddPadding(wrap, 6, 10, 6, 10)

		local topNav = InstanceUtil.Create("Frame", {
			Name = "MonthHeader",
			Size = UDim2.new(1, 0, 0, 22),
			BackgroundTransparency = 1,
			ZIndex = zBase + 1,
			Parent = wrap,
		})

		local monthLbl = InstanceUtil.Create("TextLabel", {
			Size = UDim2.new(1, -50, 1, 0),
			BackgroundTransparency = 1,
			Font = Enum.Font.GothamBold,
			Text = "",
			TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = zBase + 2,
			Parent = topNav,
		})
		Themes.Bind(monthLbl, { TextColor3 = "TextPrimary" })

		local prevBtn = InstanceUtil.Create("TextButton", {
			Name = "PrevMonth",
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -22, 0.5, 0),
			Size = UDim2.new(0, 20, 0, 20),
			BackgroundTransparency = 1,
			Text = "",
			AutoButtonColor = false,
			ZIndex = zBase + 3,
			Parent = topNav,
		})
		Pointer.Bind(prevBtn, "PointingHand")
		local prevIcon, prevParts = Icons.ChevronLeft(prevBtn, Themes.Get().TextPrimary, 10, zBase + 4)
		prevIcon.AnchorPoint = Vector2.new(0.5, 0.5)
		prevIcon.Position = UDim2.new(0.5, 0, 0.5, 0)

		local nextBtn = InstanceUtil.Create("TextButton", {
			Name = "NextMonth",
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, 0, 0.5, 0),
			Size = UDim2.new(0, 20, 0, 20),
			BackgroundTransparency = 1,
			Text = "",
			AutoButtonColor = false,
			ZIndex = zBase + 3,
			Parent = topNav,
		})
		Pointer.Bind(nextBtn, "PointingHand")
		local nextIcon, nextParts = Icons.ArrowRight(nextBtn, Themes.Get().TextPrimary, 10, zBase + 4)
		nextIcon.AnchorPoint = Vector2.new(0.5, 0.5)
		nextIcon.Position = UDim2.new(0.5, 0, 0.5, 0)

		local weekRow = InstanceUtil.Create("Frame", {
			Name = "WeekHeaders",
			Position = UDim2.new(0, 0, 0, 24),
			Size = UDim2.new(1, 0, 0, 14),
			BackgroundTransparency = 1,
			ZIndex = zBase + 1,
			Parent = wrap,
		})
		for col = 1, 7 do
			local wl = InstanceUtil.Create("TextLabel", {
				Position = UDim2.new((col - 1) / 7, 0, 0, 0),
				Size = UDim2.new(1 / 7, 0, 1, 0),
				BackgroundTransparency = 1,
				Font = Enum.Font.GothamBold,
				Text = WEEKDAYS[col],
				TextSize = 8.5,
				ZIndex = zBase + 2,
				Parent = weekRow,
			})
			Themes.Bind(wl, { TextColor3 = "TextMuted" })
		end

		local gridHolder = InstanceUtil.Create("Frame", {
			Name = "DaysGrid",
			Position = UDim2.new(0, 0, 0, 40),
			Size = UDim2.new(1, 0, 0, 126),
			BackgroundTransparency = 1,
			ZIndex = zBase + 1,
			Parent = wrap,
		})

		local dayCells = {}
		for slot = 1, 42 do
			local c = (slot - 1) % 7
			local r = math.floor((slot - 1) / 7)
			local cell = InstanceUtil.Create("TextButton", {
				Name = "DaySlot_" .. slot,
				Position = UDim2.new(c / 7, 0, 0, r * 21),
				Size = UDim2.new(1 / 7, 0, 0, 21),
				BackgroundTransparency = 1,
				Text = "",
				AutoButtonColor = false,
				ZIndex = zBase + 2,
				Parent = gridHolder,
			})
			Pointer.Bind(cell, "PointingHand")
			local circle = InstanceUtil.Create("Frame", {
				Name = "Circle",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, 0, 0.5, 0),
				Size = UDim2.new(0, 19, 0, 19),
				BorderSizePixel = 0,
				ZIndex = zBase + 3,
				Parent = cell,
			})
			InstanceUtil.AddCorner(circle, 99)

			local lbl = InstanceUtil.Create("TextLabel", {
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundTransparency = 1,
				Font = Enum.Font.GothamMedium,
				Text = "",
				TextSize = 11,
				ZIndex = zBase + 4,
				Parent = circle,
			})
			dayCells[slot] = { btn = cell, circle = circle, lbl = lbl, dayNum = nil }
		end

		local function refreshCalendar()
			local theme = Themes.Get()
			Icons.SetColor(prevParts, theme.TextPrimary)
			Icons.SetColor(nextParts, theme.TextPrimary)

			monthLbl.Text = string.format("%s %d  ›", MONTH_NAMES[viewMonth] or "April", viewYear)
			local startDow = weekdayOf(viewYear, viewMonth, 1)
			local totalDays = daysInMonth(viewYear, viewMonth)
			local today = os.date("*t")

			for slot = 1, 42 do
				local cell = dayCells[slot]
				local d = slot - startDow
				if d >= 1 and d <= totalDays then
					cell.dayNum = d
					cell.btn.Visible = true
					cell.lbl.Text = tostring(d)
					local isSel = (selDate.Year == viewYear and selDate.Month == viewMonth and selDate.Day == d)
					local isToday = today and (today.year == viewYear and today.month == viewMonth and today.day == d)
					if isSel then
						cell.circle.BackgroundColor3 = theme.PillPrimaryBg
						cell.circle.BackgroundTransparency = 0.04
						cell.lbl.Font = Enum.Font.GothamBold
						cell.lbl.TextColor3 = theme.PillPrimaryText
					elseif isToday then
						cell.circle.BackgroundColor3 = theme.ElevatedPillBg
						cell.circle.BackgroundTransparency = 0.45
						cell.lbl.Font = Enum.Font.GothamBold
						cell.lbl.TextColor3 = theme.TextPrimary
					else
						cell.circle.BackgroundTransparency = 1
						cell.lbl.Font = Enum.Font.GothamMedium
						cell.lbl.TextColor3 = theme.TextPrimary
					end
				else
					cell.dayNum = nil
					cell.btn.Visible = false
				end
			end
		end

		for slot = 1, 42 do
			local cell = dayCells[slot]
			cell.btn.MouseButton1Click:Connect(function()
				if not cell.dayNum or (withToggle and not self.Enabled) then
					return
				end
				selDate.Year = viewYear
				selDate.Month = viewMonth
				selDate.Day = cell.dayNum
				refreshCalendar()
				emitChange()
			end)
		end

		prevBtn.MouseButton1Click:Connect(function()
			viewMonth -= 1
			if viewMonth < 1 then
				viewMonth = 12
				viewYear -= 1
			end
			refreshCalendar()
		end)
		nextBtn.MouseButton1Click:Connect(function()
			viewMonth += 1
			if viewMonth > 12 then
				viewMonth = 1
				viewYear += 1
			end
			refreshCalendar()
		end)

		refreshCalendar()
		return wrap, refreshCalendar
	end

	-- Shared builder: Compact Apple Drum Wheels with isolated Tab/Camera scroll lock + smooth inertia glide animation
	local function buildWheelsBody(parent, zBase, isPopover)
		local colCount = math.max(#columnsSpec, 1)
		local _, wheelContent = InstanceUtil.CreateWheelSink(parent, zBase, "WheelsWheelSink")
		zBase = zBase + 2
		local wrap = InstanceUtil.Create("Frame", {
			Name = "WheelsBody",
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, 0),
			Size = UDim2.new(1, 0, 0, 126),
			BackgroundTransparency = 1,
			ZIndex = zBase,
			Parent = wheelContent,
		})
		if not isPopover then
			InstanceUtil.Create("UISizeConstraint", {
				MaxSize = Vector2.new(272, 126),
				Parent = wrap,
			})
		end
		bindScrollLock(wrap)
		InstanceUtil.AddPadding(wrap, 6, 8, 6, 8)

		local selectionPill = InstanceUtil.Create("Frame", {
			Name = "SelectionPill",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			Size = UDim2.new(1, -6, 0, 26),
			BorderSizePixel = 0,
			ZIndex = zBase + 1,
			Parent = wrap,
		})
		InstanceUtil.AddCorner(selectionPill, 8)
		Themes.Bind(selectionPill, { BackgroundColor3 = "ElevatedPillBg" })

		local colsHolder = InstanceUtil.Create("Frame", {
			Name = "ColumnsHolder",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			Size = UDim2.new(1, -10, 0, 112),
			BackgroundTransparency = 1,
			ClipsDescendants = true,
			ZIndex = zBase + 2,
			Parent = wrap,
		})

		local rowPitch = 22
		local colRenderers = {}

		for colIdx, colValues in ipairs(columnsSpec) do
			local maxCharLen = 0
			for _, v in ipairs(colValues) do
				if #v > maxCharLen then
					maxCharLen = #v
				end
			end
			local isWideWords = (colCount >= 3 and maxCharLen >= 7) or (colCount >= 2 and maxCharLen >= 10)
			local baseSize = isWideWords and 12 or 15
			local minSize = isWideWords and 9.5 or 10.5

			local colFrame = InstanceUtil.Create("Frame", {
				Name = "WheelCol_" .. colIdx,
				Position = UDim2.new((colIdx - 1) / colCount, 0, 0, 0),
				Size = UDim2.new(1 / colCount, 0, 1, 0),
				BackgroundTransparency = 1,
				ZIndex = zBase + 3,
				Parent = colsHolder,
			})

			local rowSlots = {}
			for rel = -3, 3 do
				local slotBtn = InstanceUtil.Create("TextButton", {
					Name = "WheelSlot_" .. rel,
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.new(0.5, 0, 0.5, rel * rowPitch),
					Size = UDim2.new(1, -4, 0, rowPitch),
					BackgroundTransparency = 1,
					Text = "",
					AutoButtonColor = false,
					ZIndex = zBase + 4,
					Parent = colFrame,
				})
				local slotLbl = InstanceUtil.Create("TextLabel", {
					Size = UDim2.new(1, 0, 1, 0),
					BackgroundTransparency = 1,
					Font = (rel == 0) and Enum.Font.GothamMedium or Enum.Font.Gotham,
					Text = "",
					TextSize = baseSize,
					TextTruncate = Enum.TextTruncate.AtEnd,
					ZIndex = zBase + 5,
					Parent = slotBtn,
				})
				rowSlots[rel] = { btn = slotBtn, lbl = slotLbl, rel = rel }
			end

			local shouldWrap = (#colValues >= 6)
			local scrollPhase = 0
			local animConn = nil

			local function renderColumn(theme)
				theme = theme or Themes.Get()
				local cur = selectedColIdx[colIdx] or 1
				local len = #colValues
				for rel, slot in pairs(rowSlots) do
					local idx = cur + rel
					if shouldWrap and len > 0 then
						idx = ((idx - 1) % len) + 1
					end
					local yOff = rel * rowPitch + scrollPhase
					slot.btn.Position = UDim2.new(0.5, 0, 0.5, yOff)
					if idx >= 1 and idx <= len and math.abs(yOff) <= rowPitch * 2.8 then
						slot.lbl.Text = colValues[idx]
						local distNorm = math.clamp(math.abs(yOff) / rowPitch, 0, 2.5)
						local t = math.clamp(distNorm / 2.2, 0, 1)
						slot.lbl.TextSize = math.round((baseSize + (minSize - baseSize) * t) * 2) / 2
						slot.lbl.Font = (distNorm < 0.45) and Enum.Font.GothamMedium or Enum.Font.Gotham
						if distNorm < 0.45 then
							slot.lbl.TextColor3 = theme.TextPrimary
							slot.lbl.TextTransparency = distNorm * 0.35
						elseif distNorm < 1.4 then
							slot.lbl.TextColor3 = theme.TextSecondary
							slot.lbl.TextTransparency = 0.25 + (distNorm - 0.45) * 0.32
						else
							slot.lbl.TextColor3 = theme.TextMuted
							slot.lbl.TextTransparency = math.clamp(0.55 + (distNorm - 1.4) * 0.36, 0, 0.94)
						end
					else
						slot.lbl.Text = ""
					end
				end
			end

			local function ensureScrollAnim()
				if animConn and animConn.Connected then
					return
				end
				animConn = RunService.RenderStepped:Connect(function(dt)
					if not colFrame.Parent or math.abs(scrollPhase) < 0.25 then
						scrollPhase = 0
						if animConn then
							animConn:Disconnect()
							animConn = nil
						end
						if colFrame.Parent then
							renderColumn(Themes.Get())
						end
						return
					end
					scrollPhase = scrollPhase * math.exp(-18 * math.clamp(dt, 1 / 240, 0.05))
					renderColumn(Themes.Get())
				end)
			end

			colFrame.Destroying:Connect(function()
				if animConn then
					animConn:Disconnect()
					animConn = nil
				end
			end)

			local function stepColumn(delta)
				local len = #colValues
				if len <= 1 then return end
				local cur = selectedColIdx[colIdx] or 1
				local nxt = cur + delta
				if shouldWrap then
					nxt = ((nxt - 1) % len) + 1
				else
					nxt = math.clamp(nxt, 1, len)
				end
				if nxt ~= cur then
					selectedColIdx[colIdx] = nxt
					scrollPhase = math.clamp(scrollPhase + (delta * rowPitch), -rowPitch * 2.4, rowPitch * 2.4)
					emitChange()
					ensureScrollAnim()
				end
			end

			local colHovered = false
			local dragActive = false
			local dragStartY = 0
			local function isWheelInteractive()
				if not colFrame.Parent or not wrap.Visible then
					return false
				end
				if withToggle and not self.Enabled then
					return false
				end
				local win = section.Window
				if win then
					if win._activeDialog ~= nil then
						return false
					end
					if not isPopover and win._activePopoverCloser ~= nil then
						return false
					end
				end
				local cur = colFrame.Parent
				while cur and cur:IsA("GuiObject") do
					if not cur.Visible then
						return false
					end
					cur = cur.Parent
				end
				return true
			end

			for rel, slot in pairs(rowSlots) do
				slot.btn.MouseButton1Click:Connect(function()
					if rel ~= 0 and isWheelInteractive() then
						stepColumn(rel)
					end
				end)
			end

			local function isCursorInCol()
				local ap = colFrame.AbsolutePosition
				local as = colFrame.AbsoluteSize
				if as.X > 0 and as.Y > 0 then
					local gm = UserInputService:GetMouseLocation()
					local win = section.Window
					local winGui = win and win.ScreenGui
					local mp = gm
					if winGui then
						local inset = winGui.IgnoreGuiInset and Vector2.zero or GuiService:GetGuiInset()
						mp = gm + winGui.AbsolutePosition - inset
					end
					local wp = wrap.AbsolutePosition
					local ws = wrap.AbsoluteSize
					local leftX = (colIdx == 1 and ws.X > 0) and math.min(ap.X, wp.X) or ap.X
					local rightX = (colIdx == colCount and ws.X > 0) and math.max(ap.X + as.X, wp.X + ws.X) or (ap.X + as.X)
					local topY = (ws.Y > 0) and math.min(ap.Y, wp.Y) or ap.Y
					local botY = (ws.Y > 0) and math.max(ap.Y + as.Y, wp.Y + ws.Y) or (ap.Y + as.Y)
					if not (mp.X >= leftX and mp.X <= rightX and mp.Y >= topY and mp.Y <= botY) then
						return false
					end
					if not isPopover and win and win.PageContainer then
						local pcPos = win.PageContainer.AbsolutePosition
						local pcSize = win.PageContainer.AbsoluteSize
						if not (mp.X >= pcPos.X and mp.X <= pcPos.X + pcSize.X and mp.Y >= pcPos.Y and mp.Y <= pcPos.Y + pcSize.Y) then
							return false
						end
					end
					return true
				end
				return colHovered
			end

			colFrame.MouseEnter:Connect(function() colHovered = true end)
			colFrame.MouseLeave:Connect(function() colHovered = false end)

			local function wheelCursor()
				if not isWheelInteractive() then
					return "Default"
				end
				return dragActive and "ClosedHand" or "OpenHand"
			end
			Pointer.Bind(colFrame, wheelCursor)

			local function handlePress(input)
				if not isWheelInteractive() then return end
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					dragActive = true
					dragStartY = input.Position.Y
					Pointer.SetDrag(colFrame, "ClosedHand")
					section.Window.WindowDragLocked = true
				end
			end

			colFrame.InputBegan:Connect(handlePress)
			for _, slot in pairs(rowSlots) do
				Pointer.Bind(slot.btn, wheelCursor)
				slot.btn.MouseEnter:Connect(function() colHovered = true end)
				slot.btn.InputBegan:Connect(handlePress)
			end

			local globalInputConn = UserInputService.InputChanged:Connect(function(input)
				if not isWheelInteractive() then return end
				if input.UserInputType == Enum.UserInputType.MouseWheel then
					if isCursorInCol() then
						stepColumn(input.Position.Z > 0 and -1 or 1)
					end
				elseif dragActive and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
					local dy = input.Position.Y - dragStartY
					if math.abs(dy) >= 18 then
						local steps = (dy > 0) and -1 or 1
						dragStartY = input.Position.Y
						stepColumn(steps)
					end
				end
			end)
			local globalEndConn = UserInputService.InputEnded:Connect(function(input)
				if dragActive and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
					dragActive = false
					Pointer.SetDrag(colFrame, nil)
					section.Window.WindowDragLocked = false
				end
			end)

			colFrame.Destroying:Connect(function()
				colHovered = false
				if globalInputConn then globalInputConn:Disconnect() end
				if globalEndConn then globalEndConn:Disconnect() end
			end)

			table.insert(colRenderers, renderColumn)
		end

		local function refreshWheels()
			local theme = Themes.Get()
			selectionPill.BackgroundTransparency = theme.IsLight and 0.35 or 0.45
			for _, fn in ipairs(colRenderers) do
				fn(theme)
			end
		end

		refreshWheels()
		return wrap, refreshWheels
	end

	-- Attach Inline / Wheels Body inside the grouped row
	local inlineBodyWrap, inlineDivider
	if style == "Inline" or style == "Wheels" then
		inlineDivider = InstanceUtil.Create("Frame", {
			Name = "HeaderDivider",
			Position = UDim2.new(0, 12, 0, headerH),
			Size = UDim2.new(1, -24, 0, 1),
			BorderSizePixel = 0,
			Visible = isExpanded,
			ZIndex = 23,
			Parent = row,
		})
		Themes.Bind(inlineDivider, { BackgroundColor3 = "RowDivider", BackgroundTransparency = "RowDividerTrans" })

		local bodyHolder = InstanceUtil.Create("Frame", {
			Name = "BodyHolder",
			Position = UDim2.new(0, 0, 0, headerH + 1),
			Size = UDim2.new(1, 0, 0, bodyH),
			BackgroundTransparency = 1,
			Visible = isExpanded,
			ZIndex = 23,
			Parent = row,
		})
		inlineBodyWrap = bodyHolder

		local bodyBuilder = (style == "Wheels" or mode == "Time" or mode == "DateTime" or mode == "Columns")
			and buildWheelsBody
			or buildCalendarBody
		local _, refreshFn = bodyBuilder(bodyHolder, 24, false)
		renderBodyFn = refreshFn
	else
		-- Compact Style: click ValuePill to open floating macOS Popover
		local activeBlocker, activePopover = nil, nil
		closePopoverFn = function()
			self.IsOpen = false
			if activePopover then
				pcall(function() activePopover:Destroy() end)
				activePopover = nil
			end
			if activeBlocker then
				pcall(function() activeBlocker:Destroy() end)
				activeBlocker = nil
			end
			local win = section.Window
			if win then
				if win._activePopoverCloser == closePopoverFn then
					win._activePopoverCloser = nil
				end
				win:PopScrollLock("ActivePopover")
			end
		end

		local function openPopover()
			local win = section.Window
			if self.IsOpen then
				if win then
					win:CloseActivePopover()
				else
					closePopoverFn()
				end
				return
			end
			if withToggle and not self.Enabled then
				return
			end
			local overlay = win and win.OverlayLayer
			if not overlay then return end

			win:SetActivePopover(closePopoverFn)
			self.IsOpen = true

			local blockerSink, blockerContent = InstanceUtil.CreateWheelSink(overlay, 505, "PickerBlockerSink")
			activeBlocker = blockerSink
			local blockerBtn = InstanceUtil.Create("TextButton", {
				Name = "PickerBlocker",
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundTransparency = 1,
				Text = "",
				AutoButtonColor = false,
				ZIndex = 507,
				Parent = blockerContent,
			})
			blockerBtn.MouseButton1Click:Connect(function()
				win:CloseActivePopover()
			end)

			local popW = 248
			local absPos = (pillBtn or row).AbsolutePosition
			local absSize = (pillBtn or row).AbsoluteSize
			local screenSize = overlay.AbsoluteSize

			local popH = (mode == "Date") and 180 or 126
			local x = math.clamp(absPos.X + absSize.X - popW, 8, math.max(8, screenSize.X - popW - 8))
			local y = absPos.Y + absSize.Y + 6
			if y + popH > screenSize.Y - 8 then
				y = math.max(8, absPos.Y - popH - 6)
			end

			activePopover = InstanceUtil.Create("Frame", {
				Name = "PickerPopover",
				Position = UDim2.new(0, x, 0, y),
				Size = UDim2.new(0, popW, 0, popH),
				BackgroundTransparency = 0,
				BorderSizePixel = 0,
				Active = true,
				ZIndex = 510,
				Parent = overlay,
			})
			Pointer.RegisterSurface(activePopover)
			InstanceUtil.AddCorner(activePopover, 12)
			Themes.Bind(activePopover, { BackgroundColor3 = "PopoverBg" })
			activePopover.BackgroundTransparency = 0
			local popStroke = InstanceUtil.AddStroke(activePopover, Color3.new(1, 1, 1), 1, 0.28)
			Themes.Bind(popStroke, { Color = "Hairline" })
			GlassSurface.AddShadow(activePopover, {
				Blur = 28,
				OffsetY = 10,
				Transparency = 0.24,
				LightTransparency = 0.58,
			})
			bindScrollLock(activePopover)

			local bodyBuilder = (mode == "Date") and buildCalendarBody or buildWheelsBody
			local bodyFrame, popRefresh = bodyBuilder(activePopover, 515, true)
			popH = bodyFrame.Size.Y.Offset
			activePopover.Size = UDim2.new(0, popW, 0, popH)
			renderBodyFn = function()
				if activePopover and activePopover.Parent then
					popRefresh()
				end
			end
		end

		if pillBtn then
			section.Window.Trove:Connect(pillBtn.MouseButton1Click, openPopover)
		end
	end

	local function setExpanded(expand)
		if style == "Compact" then return end
		if inlineDivider then inlineDivider.Visible = expand end
		if inlineBodyWrap then inlineBodyWrap.Visible = expand end
		local targetH = headerH + (expand and (bodyH + 1) or 0)
		row.Size = UDim2.new(1, 0, 0, targetH)
		section:UpdateLayout()
	end

	function self:SetEnabled(on, silent)
		local nextState = on == true
		if self.Enabled == nextState and not silent then
			return
		end
		self.Enabled = nextState
		if not nextState and closePopoverFn then
			closePopoverFn()
		end
		if style ~= "Compact" and withToggle then
			setExpanded(nextState)
		end
		refreshVisuals(true)
		if not silent then
			toggledSignal:Fire(self.Enabled)
			if type(self.ToggleCallback) == "function" then
				task.spawn(self.ToggleCallback, self.Enabled)
			end
		end
	end

	function self:GetEnabled()
		return self.Enabled
	end

	function self:SetValue(val, silent)
		if mode == "Date" and type(val) == "table" then
			selDate.Year = tonumber(val.Year) or selDate.Year
			selDate.Month = math.clamp(tonumber(val.Month) or selDate.Month, 1, 12)
			selDate.Day = math.clamp(tonumber(val.Day) or selDate.Day, 1, daysInMonth(selDate.Year, selDate.Month))
			viewYear = selDate.Year
			viewMonth = selDate.Month
			if style == "Wheels" and columnsSpec[3] then
				selectedColIdx[1] = selDate.Month
				selectedColIdx[2] = selDate.Day
				selectedColIdx[3] = table.find(columnsSpec[3], tostring(selDate.Year)) or selectedColIdx[3]
			end
		elseif mode == "Time" and type(val) == "table" then
			local hStr = use24h and string.format("%02d", tonumber(val.Hour) or 0) or tostring(val.Hour or 8)
			local mStr = string.format("%02d", tonumber(val.Minute) or 0)
			selectedColIdx[1] = table.find(columnsSpec[1], hStr) or selectedColIdx[1]
			selectedColIdx[2] = table.find(columnsSpec[2], mStr) or selectedColIdx[2]
			if not use24h and columnsSpec[3] then
				selectedColIdx[3] = (val.Period == "AM") and 1 or 2
			end
		elseif mode == "Columns" then
			if type(val) == "table" then
				for i, col in ipairs(columnsSpec) do
					if val[i] ~= nil then
						selectedColIdx[i] = table.find(col, tostring(val[i])) or selectedColIdx[i]
					end
				end
			else
				selectedColIdx[1] = table.find(columnsSpec[1], tostring(val)) or selectedColIdx[1]
			end
		end
		refreshVisuals(false)
		if not silent then
			changedSignal:Fire(self.Value)
			if type(self.Callback) == "function" then
				task.spawn(self.Callback, self.Value)
			end
		end
	end

	function self:GetValue()
		return self.Value
	end

	function self:OnChanged(fn)
		return changedSignal:Connect(fn)
	end

	function self:OnToggle(fn)
		return toggledSignal:Connect(fn)
	end

	local trove = section.Window.Trove
	trove:Add(changedSignal)
	trove:Add(toggledSignal)
	trove:Add(Themes.OnChanged(function()
		refreshVisuals(false)
	end))
	trove:Connect(headerBar:GetPropertyChangedSignal("AbsoluteSize"), function()
		local fmt = buildFormattedAndValue()
		syncHeaderSizes(fmt)
	end)
	if swBtn then
		trove:Connect(swBtn.MouseButton1Click, function()
			self:SetEnabled(not self.Enabled, false)
		end)
	end

	refreshVisuals(false)
	section:AttachRow(row, {
		Title = title,
		Description = desc or "",
		Kind = "Picker",
	})
	return self
end

return Picker
