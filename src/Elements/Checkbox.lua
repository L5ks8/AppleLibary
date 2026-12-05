--!nocheck
-- Elements/Checkbox.lua: 1:1 macOS System Settings flat grouped row with native 16x16 Checkbox

local InstanceUtil = require("Utils/Instance")
local Icons = require("Utils/Icons")
local Themes = require("Themes/Themes")
local Spring = require("Motion/Spring")
local Signal = require("Core/Signal")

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

	if hasDesc then
		local descLbl = InstanceUtil.Create("TextLabel", {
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

	-- Authentic macOS 16x16px checkbox (Radius = 4)
	local box = InstanceUtil.Create("Frame", {
		Name = "CheckBoxSquare",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.new(0, 16, 0, 16),
		BorderSizePixel = 0,
		ZIndex = 23,
		Parent = row,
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

	trove:Connect(row.MouseButton1Click, function()
		self:SetValue(not self.Value)
	end)

	render(false)
	section:AttachRow(row, {
		Title = title,
		Description = desc or "",
		Kind = "Checkbox",
	})
	return self
end

return Checkbox
