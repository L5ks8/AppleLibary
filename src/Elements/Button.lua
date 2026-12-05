--!nocheck
-- Elements/Button.lua: 1:1 macOS System Settings flat grouped row with native 24px Push Button

local TextService = game:GetService("TextService")

local InstanceUtil = require("Utils/Instance")
local Pointer = require("Utils/Pointer")
local Themes = require("Themes/Themes")
local Spring = require("Motion/Spring")
local KeybindElement = require("Elements/Keybind")
local InputElement = require("Elements/Input")
local ColorPickerElement = require("Elements/ColorPicker")

local Button = {}
Button.__index = Button

function Button.New(section, cfg)
	cfg = cfg or {}
	local title = tostring(cfg.Title or cfg.Name or "Button")
	local desc = cfg.Description and tostring(cfg.Description) or nil
	local style = cfg.Style or "Secondary" -- "Primary" | "Secondary" | "Accent" | "Destructive"
	local actionText = tostring(cfg.ActionText or (style == "Destructive" and "Reset..." or "Run"))
	local callback = cfg.Callback

	local hasDesc = desc ~= nil and desc ~= ""
	local rowH = hasDesc and 52 or 40

	local labelBounds = TextService:GetTextSize(actionText, 12, Enum.Font.GothamMedium, Vector2.new(300, 24))
	local btnW = math.clamp(math.ceil(labelBounds.X) + 22, 66, 136)

	local row = InstanceUtil.Create("Frame", {
		Name = "ButtonRow_" .. title,
		Size = UDim2.new(1, 0, 0, rowH),
		BackgroundTransparency = 1,
		ZIndex = 22,
	})
	InstanceUtil.AddPadding(row, 8, 12, 8, 12)

	local textLimitW = -(btnW + 14)
	local titleLbl = InstanceUtil.Create("TextLabel", {
		Position = UDim2.new(0, 0, 0, hasDesc and 1 or 0),
		Size = UDim2.new(1, textLimitW, 0, hasDesc and 18 or (rowH - 16)),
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
			Size = UDim2.new(1, textLimitW, 0, 15),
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

	local rightControls = InstanceUtil.Create("Frame", {
		Name = "RightControls",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.new(0, btnW, 1, 0),
		BackgroundTransparency = 1,
		ZIndex = 23,
		Parent = row,
	})
	local rightLayout = InstanceUtil.AddListLayout(
		rightControls,
		8,
		Enum.FillDirection.Horizontal,
		Enum.SortOrder.LayoutOrder,
		Enum.HorizontalAlignment.Right,
		Enum.VerticalAlignment.Center
	)

	-- Native macOS 24px Push Button (Radius = 6)
	local pushBtn = InstanceUtil.Create("TextButton", {
		Name = "PushButton",
		Size = UDim2.new(0, btnW, 0, 24),
		AutoButtonColor = false,
		Font = Enum.Font.GothamMedium,
		Text = actionText,
		TextSize = 12,
		BorderSizePixel = 0,
		LayoutOrder = 100,
		ZIndex = 24,
		Parent = rightControls,
	})
	Pointer.Bind(pushBtn, "PointingHand")
	InstanceUtil.AddCorner(pushBtn, 6)

	if style == "Primary" or style == "Accent" then
		Themes.Bind(pushBtn, { BackgroundColor3 = "ToggleOnBg" })
		pushBtn.TextColor3 = Color3.new(1, 1, 1)
		pushBtn.BackgroundTransparency = 0
	elseif style == "Destructive" then
		Themes.Bind(pushBtn, { BackgroundColor3 = "ControlBg", TextColor3 = "TextPrimary" })
		pushBtn.BackgroundTransparency = 0.08
		local st = InstanceUtil.AddStroke(pushBtn, Color3.new(1, 1, 1), 1, 0.45)
		Themes.Bind(st, { Color = "Accent" })
	else
		Themes.Bind(pushBtn, {
			BackgroundColor3 = "ControlBg",
			BackgroundTransparency = "ControlTransparency",
			TextColor3 = "TextPrimary",
		})
		local st = InstanceUtil.AddStroke(pushBtn, Color3.new(1, 1, 1), 1, 0.72)
		Themes.Bind(st, { Color = "Hairline" })
	end

	local self = setmetatable({
		Instance = row,
		ActionButton = pushBtn,
		TitleLabel = titleLbl,
		SetTitle = function(_, newTitle)
			titleLbl.Text = tostring(newTitle)
		end,
	}, Button)

	local function triggerAction()
		local prevTrans = pushBtn.BackgroundTransparency
		Spring.Tween(pushBtn, { BackgroundTransparency = math.min(0.4, prevTrans + 0.14) }, "Fast")
		task.delay(0.09, function()
			if pushBtn.Parent then
				local target = (style == "Primary" or style == "Accent" or style == "Destructive") and (style == "Destructive" and 0.08 or 0) or Themes.Get().ControlTransparency
				Spring.Tween(pushBtn, { BackgroundTransparency = target }, "Fast")
			end
		end)
		if type(callback) == "function" then
			if self.Input then
				task.spawn(callback, self.Input:GetValue())
			else
				task.spawn(callback)
			end
		end
	end

	local trove = section.Window.Trove
	trove:Connect(pushBtn.MouseEnter, function()
		local t = Themes.Get()
		if style == "Primary" or style == "Accent" then
			Spring.Tween(pushBtn, { BackgroundColor3 = t.ToggleOnBg:Lerp(Color3.new(1, 1, 1), 0.14) }, "Fast")
		else
			Spring.Tween(pushBtn, { BackgroundColor3 = t.ControlHover }, "Fast")
		end
	end)
	trove:Connect(pushBtn.MouseLeave, function()
		local t = Themes.Get()
		if style == "Primary" or style == "Accent" then
			Spring.Tween(pushBtn, { BackgroundColor3 = t.ToggleOnBg }, "Fast")
		else
			Spring.Tween(pushBtn, { BackgroundColor3 = t.ControlBg }, "Fast")
		end
	end)
	trove:Connect(pushBtn.MouseButton1Click, triggerAction)

	local function syncRightWidth()
		if not rightControls.Parent then
			return
		end
		local w = math.max(btnW, math.ceil(rightLayout.AbsoluteContentSize.X))
		rightControls.Size = UDim2.new(0, w, 1, 0)
		local cut = -(w + 12)
		titleLbl.Size = UDim2.new(1, cut, 0, hasDesc and 18 or (rowH - 16))
		if descLbl then
			descLbl.Size = UDim2.new(1, cut, 0, 15)
		end
	end
	trove:Connect(rightLayout:GetPropertyChangedSignal("AbsoluteContentSize"), syncRightWidth)

	function self:AddKeybind(subFlag, kbCfg)
		if type(subFlag) == "table" or typeof(subFlag) == "EnumItem" then
			kbCfg = subFlag
			subFlag = (type(kbCfg) == "table" and kbCfg.Flag) or (title .. "_Keybind")
		end
		local norm = (type(kbCfg) == "table" and table.clone(kbCfg)) or { Default = kbCfg }
		norm.LayoutOrder = norm.LayoutOrder or 10
		local kb = KeybindElement.CreateWidget(section, rightControls, norm, subFlag)
		trove:Add(kb:OnClick(function()
			triggerAction()
		end))
		self.Keybind = kb
		syncRightWidth()
		return kb
	end

	function self:AddInput(subFlag, inCfg)
		if type(subFlag) == "table" then
			inCfg = subFlag
			subFlag = inCfg.Flag or (title .. "_Input")
		end
		local norm = (type(inCfg) == "table" and table.clone(inCfg)) or { Default = tostring(inCfg or "") }
		norm.Width = norm.Width or 96
		norm.LayoutOrder = norm.LayoutOrder or 20
		local inp = InputElement.CreateWidget(section, rightControls, norm, subFlag)
		self.Input = inp
		syncRightWidth()
		return inp
	end

	function self:AddColorPicker(subFlag, cpCfg)
		if type(subFlag) == "table" or typeof(subFlag) == "Color3" then
			cpCfg = subFlag
			subFlag = (type(cpCfg) == "table" and cpCfg.Flag) or (title .. "_Color")
		end
		local norm = (type(cpCfg) == "table" and table.clone(cpCfg)) or { Default = cpCfg }
		norm.Inline = true
		norm.LayoutOrder = norm.LayoutOrder or 30
		local cp = ColorPickerElement.CreateWidget(section, rightControls, norm, subFlag)
		self.ColorPicker = cp
		syncRightWidth()
		return cp
	end

	if cfg.Keybind ~= nil then
		self:AddKeybind(nil, cfg.Keybind)
	end
	if cfg.Input ~= nil then
		self:AddInput(nil, cfg.Input)
	end
	if cfg.ColorPicker ~= nil then
		self:AddColorPicker(nil, cfg.ColorPicker)
	end

	syncRightWidth()
	task.defer(syncRightWidth)
	section:AttachRow(row, {
		Title = title,
		Description = desc or "",
		Kind = "Button",
	})

	return self
end

return Button
