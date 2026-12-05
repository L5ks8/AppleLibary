--!nocheck
-- Elements/Toggle.lua: 1:1 macOS System Settings flat grouped row with native 38x22 NSSwitch

local InstanceUtil = require("Utils/Instance")
local Themes = require("Themes/Themes")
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
	local rowH = hasDesc and 52 or 40

	local row = InstanceUtil.Create("TextButton", {
		Name = "Toggle_" .. (flag or title),
		Size = UDim2.new(1, 0, 0, rowH),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		ZIndex = 22,
	})
	InstanceUtil.AddPadding(row, 8, 12, 8, 12)

	local titleLbl = InstanceUtil.Create("TextLabel", {
		Position = UDim2.new(0, 0, 0, hasDesc and 1 or 0),
		Size = UDim2.new(1, -54, 0, hasDesc and 18 or (rowH - 16)),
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
			Size = UDim2.new(1, -54, 0, 15),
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

	-- Native macOS 38x22px Switch with 18x18px circular knob
	local track = InstanceUtil.Create("Frame", {
		Name = "SwitchTrack",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.new(0, 38, 0, 22),
		BorderSizePixel = 0,
		ZIndex = 23,
		Parent = row,
	})
	InstanceUtil.AddCorner(track, 11)
	local trackStroke = InstanceUtil.AddStroke(track, Color3.new(1, 1, 1), 1, 0.85)
	Themes.Bind(trackStroke, { Color = "Hairline" })

	local thumb = InstanceUtil.Create("Frame", {
		Name = "SwitchThumb",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 2, 0.5, 0),
		Size = UDim2.new(0, 18, 0, 18),
		BorderSizePixel = 0,
		ZIndex = 24,
		Parent = track,
	})
	InstanceUtil.AddCorner(thumb, 9)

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
		local targetColor = self.Value and theme.ToggleOnBg or theme.ToggleOffBg
		local thumbColor = self.Value and theme.ToggleThumbOn or theme.ToggleThumbOff
		local targetPos = self.Value and UDim2.new(0, 18, 0.5, 0) or UDim2.new(0, 2, 0.5, 0)
		if animate then
			Spring.Tween(track, { BackgroundColor3 = targetColor }, "Snappy")
			Spring.Tween(thumb, { Position = targetPos, BackgroundColor3 = thumbColor }, "Snappy")
		else
			track.BackgroundColor3 = targetColor
			thumb.BackgroundColor3 = thumbColor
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
	section:AttachRow(row, {
		Title = title,
		Description = desc or "",
		Kind = "Toggle",
	})
	return self
end

return Toggle
