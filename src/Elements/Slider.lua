--!nocheck
-- Elements/Slider.lua: Chunky Apple Control Center Liquid Glass capsule slider with inset fill & value badge

local UserInputService = game:GetService("UserInputService")

local InstanceUtil = require("Utils/Instance")
local Themes = require("Themes/Themes")
local GlassSurface = require("Glass/GlassSurface")
local Spring = require("Motion/Spring")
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

	-- Chunky 40px Apple Control Center capsule container
	local barH = math.max(36, tonumber(cfg.Height) or 40)
	local capsule = InstanceUtil.Create("Frame", {
		Name = "Slider_" .. (flag or title),
		Size = UDim2.new(1, 0, 0, barH),
		ClipsDescendants = true,
		LayoutOrder = section:_nextOrder(),
		ZIndex = 22,
		Parent = section.Container,
	})
	GlassSurface.Apply(capsule, { Role = "Control", Radius = 14 })

	-- 2px inset clipped fill track so the colored capsule fill never pokes past the outer UIStroke
	local fillTrack = InstanceUtil.Create("Frame", {
		Name = "FillTrack",
		Position = UDim2.new(0, 2, 0, 2),
		Size = UDim2.new(1, -4, 1, -4),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		ZIndex = 23,
		Parent = capsule,
	})
	InstanceUtil.AddCorner(fillTrack, 12)

	local fill = InstanceUtil.Create("Frame", {
		Name = "CapsuleFill",
		Size = UDim2.new(0, 0, 1, 0),
		BorderSizePixel = 0,
		ZIndex = 23,
		Parent = fillTrack,
	})
	InstanceUtil.AddCorner(fill, 12)
	Themes.Bind(fill, {
		BackgroundColor3 = "Accent",
	})
	fill.BackgroundTransparency = 0.16

	local fillGrad = Instance.new("UIGradient")
	fillGrad.Rotation = 0
	fillGrad.Parent = fill
	Themes.Bind(fillGrad, {
		Color = function(theme)
			return ColorSequence.new({
				ColorSequenceKeypoint.new(0, theme.Accent),
				ColorSequenceKeypoint.new(1, theme.AccentGradientEnd or theme.Accent),
			})
		end,
	})

	-- Crisp white handle bar indicator inside the leading edge of fill
	local edgeHighlight = InstanceUtil.Create("Frame", {
		Name = "LeadingEdge",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -4, 0.5, 0),
		Size = UDim2.new(0, 4, 0, 18),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0.25,
		BorderSizePixel = 0,
		ZIndex = 24,
		Parent = fill,
	})
	InstanceUtil.AddCorner(edgeHighlight, 2)

	-- Strictly bounded left Title (never collides with right ValueBadge)
	local titleLbl = InstanceUtil.Create("TextLabel", {
		Position = UDim2.new(0, 14, 0, 0),
		Size = UDim2.new(1, -108, 1, 0),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamSemibold,
		Text = title,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 25,
		Parent = capsule,
	})
	Themes.Bind(titleLbl, { TextColor3 = "TextPrimary" })

	-- Dedicated crisp dark glass value badge on right for always-high contrast
	local valueBadge = InstanceUtil.Create("Frame", {
		Name = "ValueBadge",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -8, 0.5, 0),
		Size = UDim2.new(0, 78, 0, 24),
		BorderSizePixel = 0,
		ZIndex = 25,
		Parent = capsule,
	})
	GlassSurface.Apply(valueBadge, { Role = "ValuePill", Radius = 8, SpecularGradient = false })

	local valueLbl = InstanceUtil.Create("TextLabel", {
		Size = UDim2.new(1, -8, 1, 0),
		Position = UDim2.new(0, 4, 0, 0),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
		Text = formatNum(defaultVal, rounding) .. suffix,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 26,
		Parent = valueBadge,
	})
	Themes.Bind(valueLbl, { TextColor3 = "TextPrimary" })

	-- Transparent hit catcher across the full tall capsule
	local hitArea = InstanceUtil.Create("TextButton", {
		Name = "HitArea",
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 27,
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
		Instance = capsule,
	}, Slider)

	local function render(animate)
		local alpha = math.clamp((self.Value - minVal) / (maxVal - minVal), 0, 1)
		local targetSize = UDim2.new(alpha, 0, 1, 0)
		valueLbl.Text = formatNum(self.Value, rounding) .. suffix
		edgeHighlight.Visible = alpha > 0.04
		if animate then
			Spring.Tween(fill, { Size = targetSize }, "Fast")
		else
			fill.Size = targetSize
		end
	end

	function self:SetValue(newVal, silent)
		local clamped = math.clamp(tonumber(newVal) or minVal, minVal, maxVal)
		local stepped = math.clamp(roundStep(clamped, rounding), minVal, maxVal)
		local changed = stepped ~= self.Value
		self.Value = stepped
		render(false)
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
		local absPos = capsule.AbsolutePosition.X
		local absSize = capsule.AbsoluteSize.X
		if absSize <= 0 then
			return
		end
		local alpha = math.clamp((posX - absPos) / absSize, 0, 1)
		local raw = minVal + (maxVal - minVal) * alpha
		self:SetValue(raw, false)
	end

	local sliding = false
	local trove = section.Window.Trove
	trove:Add(changedSignal)

	trove:Connect(hitArea.InputBegan, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			sliding = true
			section.Window.WindowDragLocked = true
			fill.BackgroundTransparency = 0.06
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
			fill.BackgroundTransparency = 0.16
		end
	end)

	render(false)
	return self
end

return Slider
