--!nocheck
-- Elements/Slider.lua: 1:1 MacBook Control Center Capsule Slider inside a clean flat macOS grouped row

local UserInputService = game:GetService("UserInputService")

local InstanceUtil = require("Utils/Instance")
local Themes = require("Themes/Themes")
local Signal = require("Core/Signal")

local Slider = {}
Slider.__index = Slider

local function roundStep(val, rounding)
	if not rounding or rounding <= 0 then
		return math.round(val)
	end
	local factor = 10 ^ rounding
	return math.round(val * factor) / factor
end

local function formatNum(val, rounding)
	if not rounding or rounding <= 0 then
		return tostring(math.round(val))
	end
	return string.format("%." .. tostring(rounding) .. "f", val)
end

function Slider.New(section, cfg, flag)
	cfg = cfg or {}
	local title = tostring(cfg.Title or cfg.Name or "Slider")
	local minVal = tonumber(cfg.Min) or 0
	local maxVal = tonumber(cfg.Max) or 100
	if maxVal <= minVal then
		maxVal = minVal + 1
	end
	local rounding = tonumber(cfg.Rounding) or 0
	local suffix = cfg.Suffix and tostring(cfg.Suffix) or ""
	local defaultVal = math.clamp(tonumber(cfg.Default) or minVal, minVal, maxVal)

	local trackH = math.clamp(tonumber(cfg.Height) or 26, 22, 34)
	local rowH = 38 + trackH

	local row = InstanceUtil.Create("Frame", {
		Name = "Slider_" .. (flag or title),
		Size = UDim2.new(1, 0, 0, rowH),
		BackgroundTransparency = 1,
		ZIndex = 22,
	})
	InstanceUtil.AddPadding(row, 10, 12, 10, 12)

	-- Clean top row: 13px Label left + clean 12px Value readout right (zero extra boxes)
	local titleLbl = InstanceUtil.Create("TextLabel", {
		Position = UDim2.new(0, 0, 0, 0),
		Size = UDim2.new(1, -86, 0, 18),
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

	local valueLbl = InstanceUtil.Create("TextLabel", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, 0),
		Size = UDim2.new(0, 80, 0, 18),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamSemibold,
		Text = formatNum(defaultVal, rounding) .. suffix,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Right,
		ZIndex = 23,
		Parent = row,
	})
	Themes.Bind(valueLbl, { TextColor3 = "TextSecondary" })

	-- Authentic MacBook Control Center wide Capsule Track (26px tall, zero thin lines)
	local capsule = InstanceUtil.Create("Frame", {
		Name = "ControlCenterCapsule",
		Position = UDim2.new(0, 0, 0, 22),
		Size = UDim2.new(1, 0, 0, trackH),
		ClipsDescendants = true,
		ZIndex = 23,
		Parent = row,
	})
	InstanceUtil.AddCorner(capsule, 999)
	Themes.Bind(capsule, {
		BackgroundColor3 = "SliderTrackBg",
		BackgroundTransparency = 0.25,
	})
	local capStroke = InstanceUtil.AddStroke(capsule, Color3.new(1, 1, 1), 1, 0.72)
	Themes.Bind(capStroke, { Color = "Hairline" })

	local fillTrack = InstanceUtil.Create("Frame", {
		Name = "FillTrack",
		Position = UDim2.new(0, 2, 0, 2),
		Size = UDim2.new(1, -4, 1, -4),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		ZIndex = 24,
		Parent = capsule,
	})
	InstanceUtil.AddCorner(fillTrack, 999)

	local fill = InstanceUtil.Create("Frame", {
		Name = "CapsuleFill",
		Size = UDim2.new(0, trackH - 4, 1, 0),
		BorderSizePixel = 0,
		ZIndex = 24,
		Parent = fillTrack,
	})
	InstanceUtil.AddCorner(fill, 999)
	Themes.Bind(fill, {
		BackgroundColor3 = "SliderFill",
		BackgroundTransparency = "SliderFillTransparency",
	})

	local knobSize = trackH - 4
	local knob = InstanceUtil.Create("Frame", {
		Name = "SliderKnob",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.new(0, knobSize, 0, knobSize),
		BorderSizePixel = 0,
		ZIndex = 25,
		Parent = fill,
	})
	InstanceUtil.AddCorner(knob, 999)
	Themes.Bind(knob, { BackgroundColor3 = "KnobColor" })
	InstanceUtil.AddStroke(knob, Color3.new(0, 0, 0), 1, 0.84)

	local hitArea = InstanceUtil.Create("TextButton", {
		Name = "HitArea",
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 26,
		Parent = capsule,
	})

	local changedSignal = Signal.new()
	local self = setmetatable({
		Flag = flag,
		Min = minVal,
		Max = maxVal,
		Rounding = rounding,
		Suffix = suffix,
		Value = roundStep(defaultVal, rounding),
		Callback = cfg.Callback,
		Changed = changedSignal,
		Instance = row,
	}, Slider)

	local function render()
		local alpha = math.clamp((self.Value - minVal) / (maxVal - minVal), 0, 1)
		local trackW = fillTrack.AbsoluteSize.X
		valueLbl.Text = formatNum(self.Value, rounding) .. suffix
		if trackW > knobSize then
			local pxW = knobSize + alpha * (trackW - knobSize)
			fill.Size = UDim2.new(0, math.round(pxW), 1, 0)
		else
			fill.Size = UDim2.new(math.max(0.08, alpha), 0, 1, 0)
		end
	end

	function self:SetValue(newVal, silent)
		local clamped = math.clamp(tonumber(newVal) or minVal, minVal, maxVal)
		local stepped = math.clamp(roundStep(clamped, rounding), minVal, maxVal)
		local changed = stepped ~= self.Value
		self.Value = stepped
		render()
		if changed and not silent then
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

	local function updateFromInput(posX)
		local absPos = capsule.AbsolutePosition.X + (knobSize * 0.5)
		local usableW = capsule.AbsoluteSize.X - knobSize
		if usableW <= 1 then
			return
		end
		local alpha = math.clamp((posX - absPos) / usableW, 0, 1)
		local raw = minVal + (maxVal - minVal) * alpha
		self:SetValue(raw, false)
	end

	local sliding = false
	local trove = section.Window.Trove
	trove:Add(changedSignal)
	trove:Connect(fillTrack:GetPropertyChangedSignal("AbsoluteSize"), render)

	trove:Connect(hitArea.InputBegan, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			sliding = true
			section.Window.WindowDragLocked = true
			updateFromInput(input.Position.X)
		end
	end)

	trove:Connect(UserInputService.InputChanged, function(input)
		if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			updateFromInput(input.Position.X)
		end
	end)

	trove:Connect(UserInputService.InputEnded, function(input)
		if sliding and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
			sliding = false
			section.Window.WindowDragLocked = false
		end
	end)

	render()
	task.defer(render)
	section:AttachRow(row, {
		Title = title,
		Description = cfg.Description and tostring(cfg.Description) or "",
		Kind = "Slider",
	})
	return self
end

return Slider
