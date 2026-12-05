--!nocheck
-- Elements/Checkbox.lua: 1:1 macOS System Settings flat grouped row with native 16x16 Checkbox

local InstanceUtil = require("Utils/Instance")
local Icons = require("Utils/Icons")
local Pointer = require("Utils/Pointer")
local Themes = require("Themes/Themes")
local Spring = require("Motion/Spring")
local Signal = require("Core/Signal")
local KeybindElement = require("Elements/Keybind")
local InputElement = require("Elements/Input")
local ColorPickerElement = require("Elements/ColorPicker")

local Checkbox = {}
Checkbox.__index = Checkbox

function Checkbox.New(section, cfg, flag)
	cfg = cfg or {}
	local title = tostring(cfg.Title or cfg.Name or "Checkbox")
	local desc = cfg.Description and tostring(cfg.Description) or nil
	local default = cfg.Default == true
	local hasDesc = desc ~= nil and desc ~= ""
	local rowH = hasDesc and 52 or 40

	local row = InstanceUtil.Create("TextButton", {
		Name = "Checkbox_" .. (flag or title),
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
		Size = UDim2.new(1, -32, 0, hasDesc and 18 or (rowH - 16)),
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
			Size = UDim2.new(1, -32, 0, 15),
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
		Size = UDim2.new(0, 18, 1, 0),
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

	-- Authentic macOS 16x16px checkbox (Radius = 4)
	local box = InstanceUtil.Create("Frame", {
		Name = "CheckBoxSquare",
		Size = UDim2.new(0, 16, 0, 16),
		BorderSizePixel = 0,
		LayoutOrder = 100,
		ZIndex = 23,
		Parent = rightControls,
	})
	InstanceUtil.AddCorner(box, 4)
	local boxStroke = InstanceUtil.AddStroke(box, Color3.new(1, 1, 1), 1, 0.65)

	local markIcon, markParts = Icons.Checkmark(box, Themes.Get().AccentInverse, 11, 24)
	markIcon.AnchorPoint = Vector2.new(0.5, 0.5)
	markIcon.Position = UDim2.new(0.5, 0, 0.5, 0)
	local markScale = InstanceUtil.Create("UIScale", { Scale = 1, Parent = markIcon })

	local changedSignal = Signal.new()
	local self = setmetatable({
		Flag = flag,
		Value = default,
		Callback = cfg.Callback,
		Changed = changedSignal,
		Instance = row,
	}, Checkbox)

	local function render(animate)
		local theme = Themes.Get()
		local bgColor = self.Value and theme.CheckboxCheckedBg or theme.CheckboxUncheckedBg
		local bgTrans = self.Value and 0.04 or 0.10
		local strokeColor = self.Value and theme.CheckboxCheckedBg or theme.Hairline
		local strokeTrans = self.Value and 0.15 or 0.35
		local targetScale = self.Value and 1 or 0
		markIcon.Visible = self.Value
		Icons.SetColor(markParts, theme.AccentInverse)

		if animate then
			Spring.Tween(box, { BackgroundColor3 = bgColor, BackgroundTransparency = bgTrans }, "Snappy")
			Spring.Tween(boxStroke, { Color = strokeColor, Transparency = strokeTrans }, "Snappy")
			if self.Value then
				markScale.Scale = 0.5
				Spring.Tween(markScale, { Scale = 1 }, "Bouncy")
			end
		else
			box.BackgroundColor3 = bgColor
			box.BackgroundTransparency = bgTrans
			boxStroke.Color = strokeColor
			boxStroke.Transparency = strokeTrans
			markScale.Scale = targetScale
		end
	end

	function self:SetValue(val, silent)
		local nextVal = val == true
		if self.Value == nextVal and not silent then
			return
		end
		self.Value = nextVal
		render(true)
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

	local trove = section.Window.Trove
	trove:Add(changedSignal)
	trove:Add(Themes.OnChanged(function()
		render(false)
	end))

	local function syncRightWidth()
		if not rightControls.Parent then
			return
		end
		local w = math.max(18, math.ceil(rightLayout.AbsoluteContentSize.X))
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
			subFlag = (type(kbCfg) == "table" and kbCfg.Flag) or ((flag or title) .. "_Keybind")
		end
		local norm = (type(kbCfg) == "table" and table.clone(kbCfg)) or { Default = kbCfg }
		norm.LayoutOrder = norm.LayoutOrder or 10
		local kb = KeybindElement.CreateWidget(section, rightControls, norm, subFlag)
		trove:Add(kb:OnClick(function(activeState)
			if kb:GetMode() == "Toggle" then
				self:SetValue(not self.Value)
			elseif kb:GetMode() == "Hold" then
				self:SetValue(activeState)
			else
				self:SetValue(true)
			end
		end))
		self.Keybind = kb
		syncRightWidth()
		return kb
	end

	function self:AddInput(subFlag, inCfg)
		if type(subFlag) == "table" then
			inCfg = subFlag
			subFlag = inCfg.Flag or ((flag or title) .. "_Input")
		end
		local norm = (type(inCfg) == "table" and table.clone(inCfg)) or { Default = tostring(inCfg or "") }
		norm.Width = norm.Width or 74
		norm.LayoutOrder = norm.LayoutOrder or 20
		local inp = InputElement.CreateWidget(section, rightControls, norm, subFlag)
		self.Input = inp
		syncRightWidth()
		return inp
	end

	function self:AddColorPicker(subFlag, cpCfg)
		if type(subFlag) == "table" or typeof(subFlag) == "Color3" then
			cpCfg = subFlag
			subFlag = (type(cpCfg) == "table" and cpCfg.Flag) or ((flag or title) .. "_Color")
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

	trove:Connect(row.MouseButton1Click, function()
		self:SetValue(not self.Value)
	end)

	render(false)
	syncRightWidth()
	task.defer(syncRightWidth)
	section:AttachRow(row, {
		Title = title,
		Description = desc or "",
		Kind = "Checkbox",
	})
	return self
end

return Checkbox
