--!nocheck
-- Elements/Keybind.lua: 1:1 macOS Keycap Hotkey Picker (Standalone Row & Inline Accessory with Toggle/Hold/Always Modes)

local TextService = game:GetService("TextService")
local UserInputService = game:GetService("UserInputService")

local InstanceUtil = require("Utils/Instance")
local Icons = require("Utils/Icons")
local Pointer = require("Utils/Pointer")
local Themes = require("Themes/Themes")
local GlassSurface = require("Glass/GlassSurface")
local Spring = require("Motion/Spring")
local Signal = require("Core/Signal")

local Keybind = {}
Keybind.__index = Keybind

local KEY_ALIASES = {
	RightControl = "RCtrl",
	LeftControl = "LCtrl",
	RightShift = "RShift",
	LeftShift = "LShift",
	RightAlt = "RAlt",
	LeftAlt = "LAlt",
	Space = "Space",
	Return = "Enter",
	Backspace = "Back",
	Escape = "Esc",
	MouseButton2 = "MB2",
	MouseButton3 = "MB3",
}

local function normalizeKey(raw)
	if raw == nil or raw == false or raw == "" or raw == "None" then
		return nil
	end
	if typeof(raw) == "EnumItem" then
		if raw.EnumType == Enum.KeyCode or raw.EnumType == Enum.UserInputType then
			return raw
		end
		return nil
	end
	if type(raw) == "string" then
		if raw == "MB2" then
			return Enum.UserInputType.MouseButton2
		elseif raw == "MB3" then
			return Enum.UserInputType.MouseButton3
		end
		local okK, kc = pcall(function()
			return Enum.KeyCode[raw]
		end)
		if okK and typeof(kc) == "EnumItem" then
			return kc
		end
		local okU, ut = pcall(function()
			return Enum.UserInputType[raw]
		end)
		if okU and typeof(ut) == "EnumItem" then
			return ut
		end
	end
	return nil
end

local function formatKey(key)
	if key == nil then
		return "None"
	end
	if typeof(key) == "EnumItem" then
		return KEY_ALIASES[key.Name] or key.Name
	end
	return tostring(key)
end

local function normalizeMode(m)
	if m == "Hold" or m == "Always" then
		return m
	end
	return "Toggle"
end

function Keybind.CreateWidget(section, parent, cfg, flag)
	cfg = cfg or {}
	local defaultKey = normalizeKey(cfg.Default ~= nil and cfg.Default or cfg.Key)
	local defaultMode = normalizeMode(cfg.Mode)
	local layoutOrder = tonumber(cfg.LayoutOrder) or 10

	local pill = InstanceUtil.Create("TextButton", {
		Name = "KeybindPill_" .. tostring(flag or "Key"),
		Size = UDim2.new(0, 48, 0, 24),
		AutoButtonColor = false,
		Font = Enum.Font.GothamMedium,
		Text = "",
		TextSize = 11,
		BorderSizePixel = 0,
		LayoutOrder = layoutOrder,
		ZIndex = 24,
		Parent = parent,
	})
	Pointer.Bind(pill, "PointingHand")
	InstanceUtil.AddCorner(pill, 6)
	Themes.Bind(pill, {
		BackgroundColor3 = "ControlBg",
		BackgroundTransparency = "ControlTransparency",
		TextColor3 = "TextPrimary",
	})
	local pillStroke = InstanceUtil.AddStroke(pill, Color3.new(1, 1, 1), 1, 0.72)
	Themes.Bind(pillStroke, { Color = "Hairline" })

	local changedSignal = Signal.new()
	local clickSignal = Signal.new()
	local activePopover = nil

	local self = setmetatable({
		Flag = flag,
		Value = defaultKey,
		Mode = defaultMode,
		State = (defaultMode == "Always"),
		Listening = false,
		Callback = cfg.Callback,
		Changed = changedSignal,
		Instance = pill,
	}, Keybind)

	local function closePopover()
		if activePopover and activePopover.Parent then
			activePopover:Destroy()
		end
		activePopover = nil
	end

	local function updatePillVisual()
		local display = self.Listening and "..." or formatKey(self.Value)
		pill.Text = display
		local bounds = TextService:GetTextSize(display, 11, Enum.Font.GothamMedium, Vector2.new(200, 24))
		local w = math.clamp(math.ceil(bounds.X) + 18, 36, 108)
		pill.Size = UDim2.new(0, w, 0, 24)
		local theme = Themes.Get()
		if self.Listening then
			pillStroke.Color = theme.TextSecondary
			pillStroke.Transparency = 0.25
		elseif self.Value == nil then
			pill.TextColor3 = theme.TextMuted
			pillStroke.Color = theme.Hairline
			pillStroke.Transparency = 0.72
		else
			pill.TextColor3 = theme.TextPrimary
			pillStroke.Color = theme.Hairline
			pillStroke.Transparency = 0.72
		end
	end

	function self:GetValue()
		return self.Value
	end

	function self:SetValue(newKey, silent)
		local norm = normalizeKey(newKey)
		self.Value = norm
		self.Listening = false
		updatePillVisual()
		if not silent then
			changedSignal:Fire(norm, self.Mode)
		end
	end

	function self:GetMode()
		return self.Mode
	end

	function self:SetMode(modeName, silent)
		local norm = normalizeMode(modeName)
		self.Mode = norm
		self.State = (norm == "Always")
		if not silent then
			changedSignal:Fire(self.Value, self.Mode)
			if norm == "Always" then
				clickSignal:Fire(true)
				if type(self.Callback) == "function" then
					task.spawn(self.Callback, true)
				end
			end
		end
	end

	function self:GetState()
		if self.Mode == "Always" then
			return true
		end
		return self.State
	end

	function self:OnChanged(fn)
		return changedSignal:Connect(fn)
	end

	function self:OnClick(fn)
		return clickSignal:Connect(fn)
	end

	local function openModeMenu()
		closePopover()
		local window = section.Window
		window:SetActivePopover(closePopover)

		local overlay = window.OverlayLayer
		local origin = overlay.AbsolutePosition
		local overlaySize = overlay.AbsoluteSize
		local pPos = pill.AbsolutePosition
		local pSize = pill.AbsoluteSize

		local popW = 128
		local modes = { "Toggle", "Hold", "Always" }
		local popH = (#modes * 26) + 1 + 26 + 10
		local targetX = math.clamp((pPos.X - origin.X) + pSize.X - popW, 8, math.max(8, overlaySize.X - popW - 8))
		local targetY = (pPos.Y - origin.Y) + pSize.Y + 4
		if targetY + popH > overlaySize.Y - 12 then
			targetY = math.max(12, (pPos.Y - origin.Y) - popH - 4)
		end

		local holder = InstanceUtil.Create("Frame", {
			Name = "KeybindModePopover",
			Position = UDim2.new(0, targetX, 0, targetY),
			Size = UDim2.new(0, popW, 0, popH),
			BackgroundTransparency = 1,
			ZIndex = 548,
			Parent = overlay,
		})
		Pointer.RegisterSurface(holder)
		activePopover = holder

		local pop = InstanceUtil.Create("Frame", {
			Name = "PopoverBody",
			Size = UDim2.new(1, 0, 1, 0),
			ClipsDescendants = true,
			ZIndex = 550,
			Parent = holder,
		})
		GlassSurface.AddShadow(pop, { Blur = 18, OffsetY = 5, Transparency = 0.56, LightTransparency = 0.78 })
		InstanceUtil.AddCorner(pop, 8)
		Themes.Bind(pop, {
			BackgroundColor3 = "PopoverBg",
			BackgroundTransparency = "PopoverTransparency",
		})
		local popStroke = InstanceUtil.AddStroke(pop, Color3.new(1, 1, 1), 1, 0.72)
		Themes.Bind(popStroke, { Color = "Hairline" })
		InstanceUtil.AddPadding(pop, 5, 5, 5, 5)
		local popScale = InstanceUtil.Create("UIScale", { Scale = 0.95, Parent = holder })
		Spring.Tween(popScale, { Scale = 1 }, "Fast")

		local yOff = 0
		for _, mName in ipairs(modes) do
			local selected = (self.Mode == mName)
			local btn = InstanceUtil.Create("TextButton", {
				Name = "Mode_" .. mName,
				Position = UDim2.new(0, 0, 0, yOff),
				Size = UDim2.new(1, 0, 0, 26),
				BackgroundColor3 = Themes.Get().SidebarActiveBg,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				AutoButtonColor = false,
				Text = "",
				ZIndex = 552,
				Parent = pop,
			})
			Pointer.Bind(btn, "PointingHand")
			InstanceUtil.AddCorner(btn, 5)

			if selected then
				local chk = Icons.Checkmark(btn, Themes.Get().TextPrimary, 10, 554)
				chk.AnchorPoint = Vector2.new(0, 0.5)
				chk.Position = UDim2.new(0, 8, 0.5, 0)
			end

			InstanceUtil.Create("TextLabel", {
				Position = UDim2.new(0, 26, 0, 0),
				Size = UDim2.new(1, -30, 1, 0),
				BackgroundTransparency = 1,
				Font = Enum.Font.GothamMedium,
				Text = mName,
				TextSize = 12,
				TextColor3 = selected and Themes.Get().TextPrimary or Themes.Get().TextSecondary,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 553,
				Parent = btn,
			})

			btn.MouseEnter:Connect(function()
				btn.BackgroundTransparency = 0.28
			end)
			btn.MouseLeave:Connect(function()
				btn.BackgroundTransparency = 1
			end)
			btn.MouseButton1Click:Connect(function()
				self:SetMode(mName, false)
				closePopover()
			end)
			yOff += 26
		end

		local sep = InstanceUtil.Create("Frame", {
			Position = UDim2.new(0, 4, 0, yOff),
			Size = UDim2.new(1, -8, 0, 1),
			BorderSizePixel = 0,
			ZIndex = 552,
			Parent = pop,
		})
		Themes.Bind(sep, {
			BackgroundColor3 = "RowDivider",
			BackgroundTransparency = "RowDividerTrans",
		})

		local clearBtn = InstanceUtil.Create("TextButton", {
			Name = "Mode_Clear",
			Position = UDim2.new(0, 0, 0, yOff + 1),
			Size = UDim2.new(1, 0, 0, 26),
			BackgroundColor3 = Themes.Get().CardHover,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			AutoButtonColor = false,
			Text = "",
			ZIndex = 552,
			Parent = pop,
		})
		InstanceUtil.AddCorner(clearBtn, 5)
		InstanceUtil.Create("TextLabel", {
			Position = UDim2.new(0, 26, 0, 0),
			Size = UDim2.new(1, -30, 1, 0),
			BackgroundTransparency = 1,
			Font = Enum.Font.Gotham,
			Text = "Clear Key",
			TextSize = 12,
			TextColor3 = Themes.Get().TextMuted,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 553,
			Parent = clearBtn,
		})
		clearBtn.MouseEnter:Connect(function()
			clearBtn.BackgroundTransparency = 0.35
		end)
		clearBtn.MouseLeave:Connect(function()
			clearBtn.BackgroundTransparency = 1
		end)
		clearBtn.MouseButton1Click:Connect(function()
			self:SetValue(nil, false)
			closePopover()
		end)
	end

	local trove = section.Window.Trove
	trove:Add(changedSignal)
	trove:Add(clickSignal)
	trove:Add(closePopover)
	trove:Add(Themes.OnChanged(function()
		updatePillVisual()
	end))

	trove:Connect(pill.MouseEnter, function()
		if not self.Listening then
			Spring.Tween(pill, { BackgroundColor3 = Themes.Get().ControlHover }, "Fast")
		end
	end)
	trove:Connect(pill.MouseLeave, function()
		if not self.Listening then
			Spring.Tween(pill, { BackgroundColor3 = Themes.Get().ControlBg }, "Fast")
		end
	end)

	trove:Connect(pill.MouseButton1Click, function()
		closePopover()
		self.Listening = true
		section.Window._capturingKeybind = true
		updatePillVisual()
	end)

	trove:Connect(pill.MouseButton2Click, function()
		if activePopover then
			closePopover()
		else
			openModeMenu()
		end
	end)

	trove:Connect(UserInputService.InputBegan, function(input, gpe)
		if self.Listening then
			if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.MouseButton1 then
				return
			end
			if input.UserInputType == Enum.UserInputType.Keyboard then
				if input.KeyCode == Enum.KeyCode.Escape or input.KeyCode == Enum.KeyCode.Backspace then
					self:SetValue(nil, false)
				elseif input.KeyCode ~= Enum.KeyCode.Unknown then
					self:SetValue(input.KeyCode, false)
				end
			elseif input.UserInputType == Enum.UserInputType.MouseButton2 or input.UserInputType == Enum.UserInputType.MouseButton3 then
				self:SetValue(input.UserInputType, false)
			end
			task.defer(function()
				section.Window._capturingKeybind = false
			end)
			return
		end

		if gpe or section.Window._capturingKeybind or UserInputService:GetFocusedTextBox() ~= nil then
			return
		end
		if not self.Value or not pill.Parent then
			return
		end

		local matches = false
		if self.Value.EnumType == Enum.KeyCode then
			matches = (input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == self.Value)
		elseif self.Value.EnumType == Enum.UserInputType then
			matches = (input.UserInputType == self.Value)
		end

		if not matches then
			return
		end

		if self.Mode == "Toggle" then
			self.State = not self.State
			clickSignal:Fire(self.State)
			if type(self.Callback) == "function" then
				task.spawn(self.Callback, self.State)
			end
		elseif self.Mode == "Hold" then
			self.State = true
			clickSignal:Fire(true)
			if type(self.Callback) == "function" then
				task.spawn(self.Callback, true)
			end
		else
			clickSignal:Fire(true)
			if type(self.Callback) == "function" then
				task.spawn(self.Callback, true)
			end
		end
	end)

	trove:Connect(UserInputService.InputEnded, function(input)
		if self.Listening or self.Mode ~= "Hold" or not self.Value then
			return
		end
		local matches = false
		if self.Value.EnumType == Enum.KeyCode then
			matches = (input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == self.Value)
		elseif self.Value.EnumType == Enum.UserInputType then
			matches = (input.UserInputType == self.Value)
		end
		if matches and self.State then
			self.State = false
			clickSignal:Fire(false)
			if type(self.Callback) == "function" then
				task.spawn(self.Callback, false)
			end
		end
	end)

	updatePillVisual()
	if flag and section.Library and section.Library.Options then
		section.Library.Options[flag] = self
	end
	return self
end

function Keybind.New(section, cfg, flag)
	cfg = cfg or {}
	local title = tostring(cfg.Title or cfg.Name or "Keybind")
	local desc = cfg.Description and tostring(cfg.Description) or nil
	local hasDesc = desc ~= nil and desc ~= ""
	local rowH = hasDesc and 52 or 40

	local row = InstanceUtil.Create("Frame", {
		Name = "Keybind_" .. tostring(flag or title),
		Size = UDim2.new(1, 0, 0, rowH),
		BackgroundTransparency = 1,
		ZIndex = 22,
	})
	InstanceUtil.AddPadding(row, 8, 12, 8, 12)

	local widget = Keybind.CreateWidget(section, row, cfg, flag)
	local pill = widget.Instance
	pill.AnchorPoint = Vector2.new(1, 0.5)
	pill.Position = UDim2.new(1, 0, 0.5, 0)

	local cutW = -(pill.Size.X.Offset + 14)
	local titleLbl = InstanceUtil.Create("TextLabel", {
		Position = UDim2.new(0, 0, 0, hasDesc and 1 or 0),
		Size = UDim2.new(1, cutW, 0, hasDesc and 18 or (rowH - 16)),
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

	local descLbl = nil
	if hasDesc then
		descLbl = InstanceUtil.Create("TextLabel", {
			Position = UDim2.new(0, 0, 0, 19),
			Size = UDim2.new(1, cutW, 0, 15),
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

	section.Window.Trove:Connect(pill:GetPropertyChangedSignal("Size"), function()
		local nextCut = -(pill.Size.X.Offset + 14)
		titleLbl.Size = UDim2.new(1, nextCut, 0, hasDesc and 18 or (rowH - 16))
		if descLbl then
			descLbl.Size = UDim2.new(1, nextCut, 0, 15)
		end
	end)

	widget.Row = row
	section:AttachRow(row, {
		Title = title,
		Description = desc or "",
		Kind = "Keybind",
	})
	return widget
end

return Keybind
