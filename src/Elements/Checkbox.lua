--!nocheck
-- Elements/Checkbox.lua: Rounded Apple glass checkbox with crisp animated checkmark

local InstanceUtil = require("Utils/Instance")
local Themes = require("Themes/Themes")
local GlassSurface = require("Glass/GlassSurface")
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
	local rowH = hasDesc and 52 or 38

	local row = InstanceUtil.Create("TextButton", {
		Name = "Checkbox_" .. (flag or title),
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
		Size = UDim2.new(1, -40, 0, hasDesc and 19 or (rowH - 12)),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamSemibold,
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
			Position = UDim2.new(0, 0, 0, 21),
			Size = UDim2.new(1, -40, 0, 16),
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

	local box = InstanceUtil.Create("Frame", {
		Name = "CheckBoxSquare",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.new(0, 22, 0, 22),
		BorderSizePixel = 0,
		ZIndex = 23,
		Parent = row,
	})
	InstanceUtil.AddCorner(box, 7)
	local boxStroke = InstanceUtil.AddStroke(box, Color3.new(1, 1, 1), 1, 0.75)

	local mark = InstanceUtil.Create("TextLabel", {
		Name = "CheckMark",
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
		Text = "✓",
		TextSize = 14,
		TextColor3 = Color3.new(1, 1, 1),
		ZIndex = 24,
		Parent = box,
	})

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
		local bgColor = self.Value and theme.Accent or theme.ToggleOffBg
		local bgTrans = self.Value and 0.04 or 0.45
		local strokeColor = self.Value and theme.Accent or theme.SpecularStroke
		local strokeTrans = self.Value and 0.25 or 0.72
		local markTrans = self.Value and 0 or 1

		if animate then
			Spring.Tween(box, { BackgroundColor3 = bgColor, BackgroundTransparency = bgTrans }, "Snappy")
			Spring.Tween(boxStroke, { Color = strokeColor, Transparency = strokeTrans }, "Snappy")
			Spring.Tween(mark, { TextTransparency = markTrans }, "Fast")
		else
			box.BackgroundColor3 = bgColor
			box.BackgroundTransparency = bgTrans
			boxStroke.Color = strokeColor
			boxStroke.Transparency = strokeTrans
			mark.TextTransparency = markTrans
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
	return self
end

return Checkbox
