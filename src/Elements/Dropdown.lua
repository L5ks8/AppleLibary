--!nocheck
-- Elements/Dropdown.lua: 1:1 macOS NSPopUpButton + NSMenu Popover (Small, Big, Searchable, Multi-Select, zero double-boxes)

local InstanceUtil = require("Utils/Instance")
local Icons = require("Utils/Icons")
local Pointer = require("Utils/Pointer")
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
	local rowH = hasDesc and 52 or 40
	local triggerW = isBig and 208 or 172
	local textCut = -(triggerW + 14)

	-- Flat transparent macOS GroupedFormStyle row (no nested border box!)
	local row = InstanceUtil.Create("TextButton", {
		Name = "Dropdown_" .. (flag or title),
		Size = UDim2.new(1, 0, 0, rowH),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		ZIndex = 22,
	})
	Pointer.Bind(row, "PointingHand")
	InstanceUtil.AddPadding(row, 8, 12, 8, 12)

	local titleLbl = InstanceUtil.Create("TextLabel", {
		Position = UDim2.new(0, 0, 0, hasDesc and 1 or 0),
		Size = UDim2.new(1, textCut, 0, hasDesc and 18 or (rowH - 16)),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamMedium,
		Text = title,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 23,
		Parent = row,
	})
	Themes.Bind(titleLbl, { TextColor3 = "TextPrimary" })

	if hasDesc then
		local descLbl = InstanceUtil.Create("TextLabel", {
			Position = UDim2.new(0, 0, 0, 19),
			Size = UDim2.new(1, textCut, 0, 15),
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

	-- Authentic macOS inline NSPopUpButton trigger: right-aligned label + 18x18 double-chevron badge
	local triggerFrame = InstanceUtil.Create("Frame", {
		Name = "ValuePill",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.new(0, triggerW, 0, 24),
		BackgroundTransparency = 1,
		ZIndex = 23,
		Parent = row,
	})

	local valueText = InstanceUtil.Create("TextLabel", {
		Size = UDim2.new(1, -26, 1, 0),
		Position = UDim2.new(0, 0, 0, 0),
		BackgroundTransparency = 1,
		Font = Enum.Font.Gotham,
		Text = "Select...",
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Right,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 24,
		Parent = triggerFrame,
	})
	Themes.Bind(valueText, { TextColor3 = "TextSecondary" })

	local arrowBadge = InstanceUtil.Create("Frame", {
		Name = "ArrowBadge",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.new(0, 18, 0, 18),
		BorderSizePixel = 0,
		ZIndex = 24,
		Parent = triggerFrame,
	})
	InstanceUtil.AddCorner(arrowBadge, 4)
	Themes.Bind(arrowBadge, {
		BackgroundColor3 = "ValuePillBg",
		BackgroundTransparency = "ValuePillTransparency",
	})

	local doubleIcon, doubleParts = Icons.DoubleChevron(arrowBadge, Themes.Get().TextPrimary, 11, 25)
	doubleIcon.AnchorPoint = Vector2.new(0.5, 0.5)
	doubleIcon.Position = UDim2.new(0.5, 0, 0.5, 0)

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
		ValuePill = triggerFrame,
		IsOpen = false,
	}, Dropdown)

	local function countSelected()
		local n = 0
		for _, opt in ipairs(self.Options) do
			if self.Value[opt] then
				n += 1
			end
		end
		return n
	end

	local function getSummaryText()
		if multi then
			local picked = {}
			for _, opt in ipairs(self.Options) do
				if self.Value[opt] then
					table.insert(picked, opt)
				end
			end
			if #picked == 0 then
				return "None"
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

	function self:Close()
		closePopover()
	end

	local function openPopover()
		if self.IsOpen then
			section.Window:CloseActivePopover()
			return
		end

		section.Window:SetActivePopover(closePopover)
		self.IsOpen = true

		local overlay = section.Window.OverlayLayer
		local blockerSink, blockerContent = InstanceUtil.CreateWheelSink(overlay, 540, "DropdownBlockerSink")
		activeBlocker = blockerSink
		local blocker = InstanceUtil.Create("TextButton", {
			Name = "DropdownBlocker",
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			Text = "",
			ZIndex = 542,
			Parent = blockerContent,
		})
		blocker.MouseButton1Click:Connect(function()
			section.Window:CloseActivePopover()
		end)

		local itemH = isBig and 28 or 24
		local searchH = searchable and 33 or 0
		local multiBarH = multi and 24 or 0
		local maxListH = isBig and 200 or 140
		local visibleRows = math.max(1, #self.Options)
		local listContentH = math.min(visibleRows * (itemH + 2), maxListH)
		local popH = math.max(40, searchH + multiBarH + listContentH + 14)
		local popW = isBig and 240 or 200

		local origin = overlay.AbsolutePosition
		local overlaySize = overlay.AbsoluteSize
		local rowPos = row.AbsolutePosition
		local rowSize = row.AbsoluteSize
		local trigPos = triggerFrame.AbsolutePosition
		local trigSize = triggerFrame.AbsoluteSize

		local targetX = math.clamp((trigPos.X - origin.X) + trigSize.X - popW, 8, math.max(8, overlaySize.X - popW - 8))
		local targetY = (rowPos.Y - origin.Y) + rowSize.Y + 4
		if targetY + popH > overlaySize.Y - 12 then
			targetY = math.max(12, (rowPos.Y - origin.Y) - popH - 4)
		end

		-- Native macOS NSMenu Popover (8px corner radius, 5px inner padding)
		local popoverHolder = InstanceUtil.Create("Frame", {
			Name = "DropdownPopoverHolder",
			Position = UDim2.new(0, targetX, 0, targetY),
			Size = UDim2.new(0, popW, 0, popH),
			BackgroundTransparency = 1,
			ZIndex = 548,
			Parent = overlay,
		})
		Pointer.RegisterSurface(popoverHolder)
		activePopover = popoverHolder
		self.ActivePopover = popoverHolder

		local popover = InstanceUtil.Create("Frame", {
			Name = "DropdownPopover",
			Size = UDim2.new(1, 0, 1, 0),
			ClipsDescendants = true,
			ZIndex = 550,
			Parent = popoverHolder,
		})
		GlassSurface.AddShadow(popover, { Blur = 20, OffsetY = 6, Transparency = 0.56, LightTransparency = 0.76 })
		InstanceUtil.AddCorner(popover, 8)
		Themes.Bind(popover, {
			BackgroundColor3 = "PopoverBg",
			BackgroundTransparency = "PopoverTransparency",
		})
		local popStroke = InstanceUtil.AddStroke(popover, Color3.new(1, 1, 1), 1, 0.72)
		Themes.Bind(popStroke, { Color = "Hairline" })
		local _, popSinkContent = InstanceUtil.CreateWheelSink(popover, 550, "DropdownPopoverSink")
		InstanceUtil.AddPadding(popSinkContent, 5, 5, 5, 5)

		local popScale = InstanceUtil.Create("UIScale", { Scale = 0.96, Parent = popoverHolder })
		Spring.Tween(popScale, { Scale = 1 }, "Fast")

		local yCursor = 0
		local searchBox = nil

		if searchable then
			local searchWrap = InstanceUtil.Create("Frame", {
				Name = "SearchWrap",
				Position = UDim2.new(0, 0, 0, yCursor),
				Size = UDim2.new(1, 0, 0, 26),
				BorderSizePixel = 0,
				ZIndex = 553,
				Parent = popSinkContent,
			})
			InstanceUtil.AddCorner(searchWrap, 6)
			Themes.Bind(searchWrap, {
				BackgroundColor3 = "SearchBg",
				BackgroundTransparency = "SearchTrans",
			})

			local sIcon = Icons.Search(searchWrap, Themes.Get().TextMuted, 11, 553)
			sIcon.AnchorPoint = Vector2.new(0, 0.5)
			sIcon.Position = UDim2.new(0, 8, 0.5, 0)

			local clearBtn = InstanceUtil.Create("TextButton", {
				Name = "ClearSearch",
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -4, 0.5, 0),
				Size = UDim2.new(0, 18, 0, 18),
				BackgroundTransparency = 1,
				Text = "",
				Visible = false,
				ZIndex = 554,
				Parent = searchWrap,
			})
			local cIcon = Icons.Close(clearBtn, Themes.Get().TextMuted, 9, 555)
			cIcon.AnchorPoint = Vector2.new(0.5, 0.5)
			cIcon.Position = UDim2.new(0.5, 0, 0.5, 0)

			searchBox = InstanceUtil.Create("TextBox", {
				Position = UDim2.new(0, 24, 0, 0),
				Size = UDim2.new(1, -44, 1, 0),
				BackgroundTransparency = 1,
				Font = Enum.Font.Gotham,
				PlaceholderText = "Search",
				Text = "",
				TextSize = 12,
				TextXAlignment = Enum.TextXAlignment.Left,
				ClearTextOnFocus = false,
				ZIndex = 553,
				Parent = searchWrap,
			})
			Pointer.Bind(searchBox, "IBeam")
			Themes.Bind(searchBox, {
				TextColor3 = "TextPrimary",
				PlaceholderColor3 = "TextMuted",
			})

			clearBtn.MouseButton1Click:Connect(function()
				searchBox.Text = ""
			end)
			searchBox:GetPropertyChangedSignal("Text"):Connect(function()
				clearBtn.Visible = searchBox.Text ~= ""
			end)

			local sep = InstanceUtil.Create("Frame", {
				Position = UDim2.new(0, 2, 0, yCursor + 29),
				Size = UDim2.new(1, -4, 0, 1),
				BorderSizePixel = 0,
				ZIndex = 553,
				Parent = popSinkContent,
			})
			Themes.Bind(sep, { BackgroundColor3 = "RowDivider", BackgroundTransparency = "RowDividerTrans" })

			yCursor += 33
		end

		local multiCountLbl = nil
		if multi then
			local statusBar = InstanceUtil.Create("Frame", {
				Name = "MultiStatusBar",
				Position = UDim2.new(0, 4, 0, yCursor),
				Size = UDim2.new(1, -8, 0, 20),
				BackgroundTransparency = 1,
				ZIndex = 553,
				Parent = popSinkContent,
			})

			multiCountLbl = InstanceUtil.Create("TextLabel", {
				Size = UDim2.new(1, -50, 1, 0),
				BackgroundTransparency = 1,
				Font = Enum.Font.GothamMedium,
				Text = string.format("%d selected", countSelected()),
				TextSize = 11,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 553,
				Parent = statusBar,
			})
			Themes.Bind(multiCountLbl, { TextColor3 = "TextMuted" })

			local clearAllBtn = InstanceUtil.Create("TextButton", {
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, 0, 0.5, 0),
				Size = UDim2.new(0, 42, 0, 16),
				AutoButtonColor = false,
				Font = Enum.Font.GothamMedium,
				Text = "Clear",
				TextSize = 10,
				BorderSizePixel = 0,
				ZIndex = 553,
				Parent = statusBar,
			})
			InstanceUtil.AddCorner(clearAllBtn, 4)
			Themes.Bind(clearAllBtn, { BackgroundColor3 = "ControlBg", TextColor3 = "TextSecondary" })

			yCursor += 24
		end

		local scroll = InstanceUtil.Create("ScrollingFrame", {
			Name = "OptionsScroll",
			Position = UDim2.new(0, 0, 0, yCursor),
			Size = UDim2.new(1, 0, 1, -yCursor),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ScrollBarThickness = 2,
			ScrollBarImageTransparency = 0.5,
			CanvasSize = UDim2.new(0, 0, 0, 0),
			AutomaticCanvasSize = Enum.AutomaticSize.None,
			ScrollingDirection = Enum.ScrollingDirection.Y,
			ZIndex = 553,
			Parent = popSinkContent,
		})
		Themes.Bind(scroll, { ScrollBarImageColor3 = "ScrollBar" })
		local scrollLayout = InstanceUtil.AddListLayout(scroll, 2, Enum.FillDirection.Vertical, Enum.SortOrder.LayoutOrder)

		local function syncScrollCanvas()
			scroll.CanvasSize = UDim2.new(0, 0, 0, scrollLayout.AbsoluteContentSize.Y + 2)
		end

		local itemEntries = {}

		local function refreshItems()
			local theme = Themes.Get()
			if multiCountLbl then
				multiCountLbl.Text = string.format("%d selected", countSelected())
			end
			for optName, entry in pairs(itemEntries) do
				local selected = multi and (self.Value[optName] == true) or (self.Value == optName)
				entry.Label.TextColor3 = selected and theme.TextPrimary or theme.TextSecondary
				entry.Label.Font = selected and Enum.Font.GothamSemibold or Enum.Font.Gotham
				entry.Button.BackgroundTransparency = selected and 0.40 or 1
				entry.CheckHolder.Visible = selected
				if entry.Box then
					entry.Box.BackgroundColor3 = selected and theme.CheckboxCheckedBg or theme.CheckboxUncheckedBg
					entry.Box.BackgroundTransparency = selected and 0.05 or 0.15
					Icons.SetColor(entry.CheckParts, theme.AccentInverse)
				else
					Icons.SetColor(entry.CheckParts, theme.TextPrimary)
				end
			end
		end

		for i, optName in ipairs(self.Options) do
			local itemBtn = InstanceUtil.Create("TextButton", {
				Name = "Opt_" .. optName,
				Size = UDim2.new(1, -2, 0, itemH),
				AutoButtonColor = false,
				Text = "",
				BorderSizePixel = 0,
				LayoutOrder = i,
				ZIndex = 553,
				Parent = scroll,
			})
			Pointer.Bind(itemBtn, "PointingHand")
			InstanceUtil.AddCorner(itemBtn, 5)
			Themes.Bind(itemBtn, { BackgroundColor3 = "SidebarActiveBg" })

			-- Native macOS leading checkmark / checkbox column on LEFT
			local checkHolder, checkParts, boxFrame
			if multi then
				boxFrame = InstanceUtil.Create("Frame", {
					AnchorPoint = Vector2.new(0, 0.5),
					Position = UDim2.new(0, 6, 0.5, 0),
					Size = UDim2.new(0, 14, 0, 14),
					BorderSizePixel = 0,
					ZIndex = 554,
					Parent = itemBtn,
				})
				InstanceUtil.AddCorner(boxFrame, 4)
				checkHolder, checkParts = Icons.Checkmark(boxFrame, Themes.Get().AccentInverse, 9, 555)
				checkHolder.AnchorPoint = Vector2.new(0.5, 0.5)
				checkHolder.Position = UDim2.new(0.5, 0, 0.5, 0)
			else
				checkHolder, checkParts = Icons.Checkmark(itemBtn, Themes.Get().TextPrimary, 10, 554)
				checkHolder.AnchorPoint = Vector2.new(0, 0.5)
				checkHolder.Position = UDim2.new(0, 7, 0.5, 0)
			end

			local lbl = InstanceUtil.Create("TextLabel", {
				Position = UDim2.new(0, 24, 0, 0),
				Size = UDim2.new(1, -28, 1, 0),
				BackgroundTransparency = 1,
				Font = Enum.Font.Gotham,
				Text = optName,
				TextSize = 12,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 554,
				Parent = itemBtn,
			})

			itemEntries[optName] = {
				Button = itemBtn,
				Label = lbl,
				CheckHolder = checkHolder,
				CheckParts = checkParts,
				Box = boxFrame,
			}

			itemBtn.MouseEnter:Connect(function()
				itemBtn.BackgroundTransparency = Themes.Get().SidebarActiveTrans
				lbl.TextColor3 = Themes.Get().SidebarActiveText
			end)
			itemBtn.MouseLeave:Connect(function()
				refreshItems()
			end)

			itemBtn.MouseButton1Click:Connect(function()
				if multi then
					self.Value[optName] = not (self.Value[optName] == true)
					updateHeaderText()
					refreshItems()
					fireChange()
				else
					self:SetValue(optName, false)
					section.Window:CloseActivePopover()
				end
			end)
		end

		if multi and popover:FindFirstChild("MultiStatusBar") then
			local clearAllBtn = popover.MultiStatusBar:FindFirstChildOfClass("TextButton")
			if clearAllBtn then
				clearAllBtn.MouseButton1Click:Connect(function()
					table.clear(self.Value)
					updateHeaderText()
					refreshItems()
					fireChange()
				end)
			end
		end

		if searchBox then
			searchBox:GetPropertyChangedSignal("Text"):Connect(function()
				local q = string.lower(searchBox.Text)
				for optName, entry in pairs(itemEntries) do
					entry.Button.Visible = (q == "") or (string.find(string.lower(optName), q, 1, true) ~= nil)
				end
				syncScrollCanvas()
			end)
		end

		refreshItems()
		syncScrollCanvas()
	end

	function self:Open()
		if not self.IsOpen then
			openPopover()
		end
	end

	local trove = section.Window.Trove
	trove:Add(changedSignal)
	trove:Add(closePopover)
	trove:Add(Themes.OnChanged(function(theme)
		Icons.SetColor(doubleParts, theme.TextPrimary)
	end))
	trove:Connect(row.MouseButton1Click, function()
		openPopover()
	end)

	updateHeaderText()
	section:AttachRow(row, {
		Title = title,
		Description = desc or "",
		Kind = "Dropdown",
	})
	return self
end

return Dropdown
