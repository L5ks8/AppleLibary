--!nocheck
-- Elements/AccentPicker.lua: Native macOS System Settings Accent Color circular swatch picker row

local InstanceUtil = require("Utils/Instance")
local Themes = require("Themes/Themes")
local Spring = require("Motion/Spring")
local Signal = require("Core/Signal")

local AccentPicker = {}
AccentPicker.__index = AccentPicker

function AccentPicker.New(section, cfg, flag)
	cfg = cfg or {}
	local title = tostring(cfg.Title or cfg.Name or "Accent Color")
	local accentNames = Themes.GetAccentNames()
	local defaultAccent = cfg.Default and tostring(cfg.Default) or Themes.GetAccentName()

	local row = InstanceUtil.Create("Frame", {
		Name = "AccentPicker_" .. (flag or title),
		Size = UDim2.new(1, 0, 0, 42),
		BackgroundTransparency = 1,
		ZIndex = 22,
	})
	InstanceUtil.AddPadding(row, 8, 12, 8, 12)

	local dotsTotalW = (#accentNames * 18) + ((#accentNames - 1) * 8)
	local titleLbl = InstanceUtil.Create("TextLabel", {
		Position = UDim2.new(0, 0, 0, 0),
		Size = UDim2.new(1, -(dotsTotalW + 14), 1, 0),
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

	local swatchRow = InstanceUtil.Create("Frame", {
		Name = "SwatchRow",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.new(0, dotsTotalW, 0, 22),
		BackgroundTransparency = 1,
		ZIndex = 23,
		Parent = row,
	})
	InstanceUtil.AddListLayout(swatchRow, 8, Enum.FillDirection.Horizontal, Enum.SortOrder.LayoutOrder, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center)

	local changedSignal = Signal.new()
	local self = setmetatable({
		Flag = flag,
		Value = defaultAccent,
		Callback = cfg.Callback,
		Changed = changedSignal,
		Instance = row,
	}, AccentPicker)

	local dots = {}

	local function render()
		local active = Themes.GetAccentName()
		self.Value = active
		for name, entry in pairs(dots) do
			local isSelected = (name == active)
			entry.CenterDot.Visible = isSelected
			entry.Stroke.Transparency = isSelected and 0.35 or 0.78
			Spring.Tween(entry.Scale, { Scale = isSelected and 1.08 or 1.0 }, "Fast")
		end
	end

	function self:SetValue(accentName, silent)
		if Themes.SetAccent(accentName) then
			self.Value = accentName
			render()
			if not silent then
				changedSignal:Fire(accentName)
				if type(self.Callback) == "function" then
					task.spawn(self.Callback, accentName)
				end
			end
		end
	end

	function self:GetValue()
		return self.Value
	end

	function self:OnChanged(fn)
		return changedSignal:Connect(fn)
	end

	for i, name in ipairs(accentNames) do
		local color = Themes.GetAccentColor(name)
		local btn = InstanceUtil.Create("TextButton", {
			Name = "Swatch_" .. name,
			Size = UDim2.new(0, 18, 0, 18),
			BackgroundColor3 = color,
			BorderSizePixel = 0,
			Text = "",
			AutoButtonColor = false,
			LayoutOrder = i,
			ZIndex = 24,
			Parent = swatchRow,
		})
		InstanceUtil.AddCorner(btn, 9)
		local stroke = InstanceUtil.AddStroke(btn, Color3.new(1, 1, 1), 1, 0.78)
		local scale = InstanceUtil.Create("UIScale", { Scale = 1, Parent = btn })

		local centerDot = InstanceUtil.Create("Frame", {
			Name = "ActiveCenterDot",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			Size = UDim2.new(0, 7, 0, 7),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BorderSizePixel = 0,
			Visible = false,
			ZIndex = 25,
			Parent = btn,
		})
		InstanceUtil.AddCorner(centerDot, 4)

		dots[name] = {
			Button = btn,
			Stroke = stroke,
			Scale = scale,
			CenterDot = centerDot,
		}

		btn.MouseButton1Click:Connect(function()
			self:SetValue(name, false)
		end)
	end

	local trove = section.Window.Trove
	trove:Add(changedSignal)
	trove:Add(Themes.OnChanged(function()
		render()
	end))

	if defaultAccent and defaultAccent ~= Themes.GetAccentName() then
		Themes.SetAccent(defaultAccent)
	end
	render()
	section:AttachRow(row, {
		Title = title,
		Description = cfg.Description and tostring(cfg.Description) or "",
		Kind = "AccentPicker",
	})
	return self
end

return AccentPicker
