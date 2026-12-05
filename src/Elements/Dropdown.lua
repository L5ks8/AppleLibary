--!nocheck
-- Elements/Dropdown.lua: Unified Small, Big, Searchable & Multi-Select Apple Glass Dropdown

local Workspace = game:GetService("Workspace")

local InstanceUtil = require("Utils/Instance")
local Themes = require("Themes/Themes")
local GlassSurface = require("Glass/GlassSurface")
local Spring = require("Motion/Spring")
local Signal = require("Core/Signal")

local Dropdown = {}
Dropdown.__index = Dropdown

function Dropdown.New(section, cfg, flag)
	cfg = cfg or {}
	local title = tostring(cfg.Title or cfg.Name or "Dropdown")
	local desc = cfg.Description and tostring(cfg.Description) or nil
	local sizeMode = cfg.Size or "Small" -- "Small" | "Big"
	local isBig = sizeMode == "Big"
	local searchable = cfg.Searchable == true
	local multi = cfg.Multi == true
	local optionsList = {}
	if type(cfg.Values) == "table" then
		for i, v in ipairs(cfg.Values) do
			optionsList[i] = tostring(v)
		end
	elseif type(cfg.Options) == "table" then
		for i, v in ipairs(cfg.Options) do
			optionsList[i] = tostring(v)
		end
	end

	local hasDesc = isBig and desc ~= nil and desc ~= ""
	local rowH = hasDesc and 54 or (isBig and 44 or 36)

	local row = InstanceUtil.Create("TextButton", {
		Name = "Dropdown_" .. (flag or title),
		Size = UDim2.new(1, 0, 0, rowH),
		AutoButtonColor = false,
		Text = "",
		LayoutOrder = section:_nextOrder(),
		ZIndex = 22,
		Parent = section.Container,
	})
	GlassSurface.Apply(row, { Role = "Control", Radius = 11 })
	InstanceUtil.AddPadding(row, 6, 12, 6, 14)

	local titleLbl = InstanceUtil.Create("TextLabel", {
		Position = UDim2.new(0, 0, 0, hasDesc and 2 or 0),
		Size = UDim2.new(0.48, 0, 0, hasDesc and 19 or (rowH - 12)),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamSemibold,
		Text = title,
		TextSize = isBig and 13 or 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 23,
		Parent = row,
	})
	Themes.Bind(titleLbl, { TextColor3 = "TextPrimary" })

	if hasDesc then
		local descLbl = InstanceUtil.Create("TextLabel", {
			Position = UDim2.new(0, 0, 0, 22),
			Size = UDim2.new(0.55, 0, 0, 16),
			BackgroundTransparency = 1,
			Font = Enum.Font.Gotham,
			Text = desc,
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 23,
			Parent = row,
		})
		Themes.Bind(descLbl, { TextColor3 = "TextMuted" })
	end

	local valuePill = InstanceUtil.Create("Frame", {
		Name = "ValuePill",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -18, 0.5, 0),
		Size = UDim2.new(0.46, -18, 0, isBig and 26 or 22),
		BorderSizePixel = 0,
		ZIndex = 23,
		Parent = row,
	})
	InstanceUtil.AddCorner(valuePill, 8)
	Themes.Bind(valuePill, { BackgroundColor3 = "CardBg" })
	local pillStroke = InstanceUtil.AddStroke(valuePill, Color3.new(1, 1, 1), 1, 0.88)
	Themes.Bind(pillStroke, { Color = "SpecularStroke" })

	local valueText = InstanceUtil.Create("TextLabel", {
		Size = UDim2.new(1, -12, 1, 0),
		Position = UDim2.new(0, 6, 0, 0),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamSemibold,
		Text = "Select...",
		TextSize = 11,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 24,
		Parent = valuePill,
	})
	Themes.Bind(valueText, { TextColor3 = "TextSecondary" })

	local chevron = InstanceUtil.Create("TextLabel", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.new(0, 14, 0, 14),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
		Text = "⌄",
		TextSize = 14,
		ZIndex = 23,
		Parent = row,
	})
	Themes.Bind(chevron, { TextColor3 = "TextMuted" })

	local changedSignal = Signal.new()

	local initialVal
	if multi then
		initialVal = {}
		if type(cfg.Default) == "table" then
			for k, v in pairs(cfg.Default) do
				if type(k) == "number" then
					initialVal[tostring(v)] = true
				elseif v == true then
					initialVal[tostring(k)] = true
				end
			end
		end
	else
		initialVal = cfg.Default ~= nil and tostring(cfg.Default) or (optionsList[1] or nil)
	end

	local self = setmetatable({
		Flag = flag,
		Options = optionsList,
		Multi = multi,
		Searchable = searchable,
		SizeMode = sizeMode,
		Value = initialVal,
		Callback = cfg.Callback,
		Changed = changedSignal,
		Instance = row,
		IsOpen = false,
	}, Dropdown)

	local function getSummaryText()
		if multi then
			local picked = {}
			for _, opt in ipairs(self.Options) do
				if self.Value[opt] then
					table.insert(picked, opt)
				end
			end
			if #picked == 0 then
				return "None selected"
			elseif #picked <= 2 then
				return table.concat(picked, ", ")
			else
				return string.format("%s (+%d)", picked[1], #picked - 1)
			end
		else
			return self.Value and tostring(self.Value) or "Select..."
		end
	end

	local activeBlocker = nil
	local activePopover = nil

	local function closePopover()
		if not self.IsOpen then
			return
		end
		self.IsOpen = false
		chevron.Text = "⌄"
		if activePopover then
			pcall(function()
				activePopover:Destroy()
			end)
			activePopover = nil
		end
		if activeBlocker then
			pcall(function()
				activeBlocker:Destroy()
			end)
			activeBlocker = nil
		end
	end

	local function fireChange()
		local out = self:GetValue()
		changedSignal:Fire(out)
		if type(self.Callback) == "function" then
			task.spawn(self.Callback, out)
		end
	end

	local function updateHeaderText()
		valueText.Text = getSummaryText()
	end

	function self:GetValue()
		if multi then
			local list = {}
			for _, opt in ipairs(self.Options) do
				if self.Value[opt] then
					table.insert(list, opt)
				end
			end
			return list
		end
		return self.Value
	end

	function self:SetValue(val, silent)
		if multi then
			local nextMap = {}
			if type(val) == "table" then
				for k, v in pairs(val) do
					if type(k) == "number" then
						nextMap[tostring(v)] = true
					elseif v == true then
						nextMap[tostring(k)] = true
					end
				end
			end
			self.Value = nextMap
		else
			self.Value = val ~= nil and tostring(val) or nil
		end
		updateHeaderText()
		if not silent then
			fireChange()
		end
	end

	function self:SetValues(newList)
		table.clear(self.Options)
		if type(newList) == "table" then
			for i, v in ipairs(newList) do
				self.Options[i] = tostring(v)
			end
		end
		updateHeaderText()
		if self.IsOpen then
			closePopover()
		end
	end

	function self:OnChanged(fn)
		return changedSignal:Connect(fn)
	end

	local function openPopover()
		if self.IsOpen then
			closePopover()
			return
		end
		self.IsOpen = true
		chevron.Text = "⌃"

		local overlay = section.Window.OverlayLayer
		local blocker = InstanceUtil.Create("TextButton", {
			Name = "DropdownBlocker",
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			Text = "",
			ZIndex = 540,
			Parent = overlay,
		})
		activeBlocker = blocker
		blocker.MouseButton1Click:Connect(closePopover)

		local itemH = isBig and 32 or 26
		local searchH = searchable and 34 or 0
		local maxListH = isBig and 210 or 136
		local listContentH = math.min(#self.Options * (itemH + 4), maxListH)
		local popH = math.max(52, searchH + listContentH + 20)
		local popW = math.max(row.AbsoluteSize.X, isBig and 260 or 210)

		local absPos = row.AbsolutePosition
		local absSize = row.AbsoluteSize
		local viewport = (Workspace.CurrentCamera and Workspace.CurrentCamera.ViewportSize) or Vector2.new(1280, 720)
		local targetX = math.clamp(absPos.X + absSize.X - popW, 8, viewport.X - popW - 8)
		local targetY = absPos.Y + absSize.Y + 6
		if targetY + popH > viewport.Y - 12 then
			targetY = math.max(12, absPos.Y - popH - 6)
		end

		local popover = InstanceUtil.Create("Frame", {
			Name = "DropdownPopover",
			Position = UDim2.new(0, targetX, 0, targetY),
			Size = UDim2.new(0, popW, 0, 0),
			ClipsDescendants = true,
			ZIndex = 550,
			Parent = overlay,
		})
		activePopover = popover
		GlassSurface.Apply(popover, { Role = "Popover", Radius = 12 })
		InstanceUtil.AddPadding(popover, 8, 8, 8, 8)

		local listTopOffset = 0
		local searchBox = nil
		if searchable then
			listTopOffset = 34
			local searchWrap = InstanceUtil.Create("Frame", {
				Name = "SearchWrap",
				Size = UDim2.new(1, 0, 0, 28),
				ZIndex = 552,
				Parent = popover,
			})
			GlassSurface.Apply(searchWrap, { Role = "Control", Radius = 8, SpecularGradient = false })
			InstanceUtil.AddPadding(searchWrap, 0, 8, 0, 8)

			searchBox = InstanceUtil.Create("TextBox", {
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundTransparency = 1,
				Font = Enum.Font.Gotham,
				PlaceholderText = "Search options...",
				Text = "",
				TextSize = 12,
				TextXAlignment = Enum.TextXAlignment.Left,
				ClearTextOnFocus = false,
				ZIndex = 553,
				Parent = searchWrap,
			})
			Themes.Bind(searchBox, {
				TextColor3 = "TextPrimary",
				PlaceholderColor3 = "TextMuted",
			})
		end

		local scroll = InstanceUtil.Create("ScrollingFrame", {
			Name = "OptionsScroll",
			Position = UDim2.new(0, 0, 0, listTopOffset),
			Size = UDim2.new(1, 0, 1, -listTopOffset),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ScrollBarThickness = 2,
			ScrollBarImageTransparency = 0.45,
			CanvasSize = UDim2.new(0, 0, 0, 0),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			ZIndex = 552,
			Parent = popover,
		})
		Themes.Bind(scroll, { ScrollBarImageColor3 = "ScrollBar" })
		InstanceUtil.AddListLayout(scroll, 4, Enum.FillDirection.Vertical, Enum.SortOrder.LayoutOrder)

		local itemButtons = {}

		local function refreshItems()
			local theme = Themes.Get()
			for optName, entry in pairs(itemButtons) do
				local selected = multi and (self.Value[optName] == true) or (self.Value == optName)
				entry.Check.Text = selected and "✓" or ""
				entry.Label.TextColor3 = selected and theme.Accent or theme.TextPrimary
				entry.Button.BackgroundTransparency = selected and 0.10 or 0.45
			end
		end

		for i, optName in ipairs(self.Options) do
			local itemBtn = InstanceUtil.Create("TextButton", {
				Name = "Opt_" .. optName,
				Size = UDim2.new(1, -4, 0, itemH),
				AutoButtonColor = false,
				Text = "",
				BorderSizePixel = 0,
				LayoutOrder = i,
				ZIndex = 553,
				Parent = scroll,
			})
			InstanceUtil.AddCorner(itemBtn, 8)
			Themes.Bind(itemBtn, { BackgroundColor3 = "ControlBg" })

			local lbl = InstanceUtil.Create("TextLabel", {
				Position = UDim2.new(0, 10, 0, 0),
				Size = UDim2.new(1, -34, 1, 0),
				BackgroundTransparency = 1,
				Font = Enum.Font.GothamSemibold,
				Text = optName,
				TextSize = isBig and 12 or 11,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 554,
				Parent = itemBtn,
			})

			local chk = InstanceUtil.Create("TextLabel", {
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -8, 0.5, 0),
				Size = UDim2.new(0, 16, 0, 16),
				BackgroundTransparency = 1,
				Font = Enum.Font.GothamBold,
				Text = "",
				TextSize = 13,
				ZIndex = 554,
				Parent = itemBtn,
			})
			Themes.Bind(chk, { TextColor3 = "Accent" })

			itemButtons[optName] = {
				Button = itemBtn,
				Label = lbl,
				Check = chk,
			}

			itemBtn.MouseButton1Click:Connect(function()
				if multi then
					self.Value[optName] = not (self.Value[optName] == true)
					updateHeaderText()
					refreshItems()
					fireChange()
				else
					self:SetValue(optName, false)
					closePopover()
				end
			end)
		end

		if searchBox then
			searchBox:GetPropertyChangedSignal("Text"):Connect(function()
				local q = string.lower(searchBox.Text)
				for optName, entry in pairs(itemButtons) do
					entry.Button.Visible = (q == "") or (string.find(string.lower(optName), q, 1, true) ~= nil)
				end
			end)
		end

		refreshItems()
		Spring.Tween(popover, { Size = UDim2.new(0, popW, 0, popH) }, "Snappy")
	end

	local trove = section.Window.Trove
	trove:Add(changedSignal)
	trove:Add(closePopover)
	trove:Connect(row.MouseButton1Click, function()
		openPopover()
	end)

	updateHeaderText()
	return self
end

return Dropdown
