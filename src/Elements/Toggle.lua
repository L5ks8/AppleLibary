--!nocheck
-- Elements/Toggle.lua: Apple iOS pill switch toggle with spring thumb animation

local InstanceUtil = require("Utils/Instance")
local Themes = require("Themes/Themes")
local GlassSurface = require("Glass/GlassSurface")
local Spring = require("Motion/Spring")
local Signal = require("Core/Signal")

local Toggle = {}
Toggle.__index = Toggle

function Toggle.New(section, cfg, flag)
	cfg = cfg or {}
	local title = tostring(cfg.Title or cfg.Name or "Toggle")
	local desc = cfg.Description and tostring(cfg.Description) or nil
	local default = cfg.Default == true
	local hasDesc = desc ~= nil and desc ~= ""
	local rowH = hasDesc and 52 or 38

	local row = InstanceUtil.Create("TextButton", {
		Name = "Toggle_" .. (flag or title),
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
		Size = UDim2.new(1, -56, 0, hasDesc and 19 or (rowH - 12)),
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
			Size = UDim2.new(1, -56, 0, 16),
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

	local track = InstanceUtil.Create("Frame", {
		Name = "SwitchTrack",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.new(0, 44, 0, 24),
		BorderSizePixel = 0,
		ZIndex = 23,
		Parent = row,
	})
	InstanceUtil.AddCorner(track, 12)
	local trackStroke = InstanceUtil.AddStroke(track, Color3.new(1, 1, 1), 1, 0.85)
	Themes.Bind(trackStroke, { Color = "SpecularStroke" })

	local thumb = InstanceUtil.Create("Frame", {
		Name = "SwitchThumb",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 3, 0.5, 0),
		Size = UDim2.new(0, 18, 0, 18),
		BorderSizePixel = 0,
		ZIndex = 24,
		Parent = track,
	})
	InstanceUtil.AddCorner(thumb, 9)
	Themes.Bind(thumb, { BackgroundColor3 = "KnobColor" })

	local changedSignal = Signal.new()
	local self = setmetatable({
		Flag = flag,
		Value = default,
		Callback = cfg.Callback,
		Changed = changedSignal,
		Instance = row,
	}, Toggle)

	local function render(animate)
		local theme = Themes.Get()
		local targetColor = self.Value and theme.Accent or theme.ToggleOffBg
		local targetPos = self.Value and UDim2.new(0, 23, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
		if animate then
			Spring.Tween(track, { BackgroundColor3 = targetColor }, "Snappy")
			Spring.Tween(thumb, { Position = targetPos }, "Bouncy")
		else
			track.BackgroundColor3 = targetColor
			thumb.Position = targetPos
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

return Toggle
