--!nocheck
-- Elements/Slider.lua: Native macOS Monochrome Linear (plain/ticked) & Control Center Capsule sliders

local UserInputService = game:GetService("UserInputService")

local InstanceUtil = require("Utils/Instance")
local Pointer = require("Utils/Pointer")
local Themes = require("Themes/Themes")
local Spring = require("Motion/Spring")
local Signal = require("Core/Signal")

local Slider = {}
Slider.__index = Slider

local function roundPrecision(val, rounding)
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
	local desc = cfg.Description and tostring(cfg.Description) or nil
	local hasDesc = desc ~= nil and desc ~= ""

	local minVal = tonumber(cfg.Min) or 0
	local maxVal = tonumber(cfg.Max) or 100
	if maxVal <= minVal then
		maxVal = minVal + 1
	end

	local style = (cfg.Style == "Capsule") and "Capsule" or "Linear"
	local ticks = tonumber(cfg.Ticks)
	local tickMarks = cfg.TickMarks == true or (ticks ~= nil and ticks >= 2)
	local stepVal = tonumber(cfg.Step)
	local rounding = tonumber(cfg.Rounding) or 0
	local suffix = cfg.Suffix and tostring(cfg.Suffix) or ""

	if tickMarks and not ticks then
		if stepVal and stepVal > 0 then
			ticks = math.clamp(math.round((maxVal - minVal) / stepVal) + 1, 2, 13)
		else
			ticks = 9
		end
	end

	local snapToTicks = cfg.SnapToTicks == true or (tickMarks and stepVal ~= nil)
	if not stepVal and snapToTicks and ticks and ticks >= 2 then
		stepVal = (maxVal - minVal) / (ticks - 1)
	end

	local defaultVal = math.clamp(tonumber(cfg.Default) or minVal, minVal, maxVal)

	local function normalizeValue(raw)
		local v = math.clamp(tonumber(raw) or minVal, minVal, maxVal)
		if stepVal and stepVal > 0 then
			v = minVal + math.round((v - minVal) / stepVal) * stepVal
			v = math.clamp(v, minVal, maxVal)
		end
		return math.clamp(roundPrecision(v, rounding), minVal, maxVal)
	end

	local trackH = math.clamp(tonumber(cfg.Height) or 26, 22, 34)
	local rowH
	if style == "Capsule" then
		rowH = (hasDesc and 52 or 38) + trackH
	else
		local sliderAreaH = tickMarks and 26 or 18
		rowH = (hasDesc and 42 or 28) + sliderAreaH
	end

	local row = InstanceUtil.Create("Frame", {
		Name = "Slider_" .. tostring(flag or title),
		Size = UDim2.new(1, 0, 0, rowH),
		BackgroundTransparency = 1,
		ZIndex = 22,
	})
	InstanceUtil.AddPadding(row, 8, 12, 8, 12)

	local titleLbl = InstanceUtil.Create("TextLabel", {
		Position = UDim2.new(0, 0, 0, 0),
		Size = UDim2.new(1, -72, 0, 18),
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
			Position = UDim2.new(0, 0, 0, 18),
			Size = UDim2.new(1, -72, 0, 14),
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

	local valueLbl = InstanceUtil.Create("TextLabel", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, 0),
		Size = UDim2.new(0, 68, 0, 18),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamSemibold,
		Text = "",
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Right,
		ZIndex = 23,
		Parent = row,
	})
	Themes.Bind(valueLbl, { TextColor3 = "TextSecondary" })

	local changedSignal = Signal.new()
	local self = setmetatable({
		Flag = flag,
		Min = minVal,
		Max = maxVal,
		Step = stepVal,
		Rounding = rounding,
		Suffix = suffix,
		Style = style,
		Value = normalizeValue(defaultVal),
		Callback = cfg.Callback,
		Changed = changedSignal,
		Instance = row,
	}, Slider)

	local trove = section.Window.Trove
	trove:Add(changedSignal)

	local renderFn

	function self:SetValue(newVal, silent)
		local stepped = normalizeValue(newVal)
		local changed = math.abs(stepped - self.Value) > 1e-9
		self.Value = stepped
		if renderFn then
			renderFn()
		end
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

	local function attachDrag(hitTarget, computeAlphaFn)
		local sliding = false
		Pointer.Bind(hitTarget, function()
			return sliding and "ClosedHand" or "OpenHand"
		end)
		trove:Connect(hitTarget.InputBegan, function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				sliding = true
				Pointer.SetDrag(hitTarget, "ClosedHand")
				section.Window.WindowDragLocked = true
				local alpha = computeAlphaFn(input.Position.X)
				if alpha ~= nil then
					self:SetValue(minVal + (maxVal - minVal) * alpha, false)
				end
			end
		end)
		trove:Connect(UserInputService.InputChanged, function(input)
			if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
				local alpha = computeAlphaFn(input.Position.X)
				if alpha ~= nil then
					self:SetValue(minVal + (maxVal - minVal) * alpha, false)
				end
			end
		end)
		trove:Connect(UserInputService.InputEnded, function(input)
			if sliding and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
				sliding = false
				Pointer.SetDrag(hitTarget, nil)
				section.Window.WindowDragLocked = false
			end
		end)
	end

	if style == "Capsule" then
		local capsuleTop = hasDesc and 36 or 22
		local capsule = InstanceUtil.Create("Frame", {
			Name = "ControlCenterCapsule",
			Position = UDim2.new(0, 0, 0, capsuleTop),
			Size = UDim2.new(1, 0, 0, trackH),
			ClipsDescendants = true,
			ZIndex = 23,
			Parent = row,
		})
		InstanceUtil.AddCorner(capsule, 999)
		Themes.Bind(capsule, { BackgroundColor3 = "SliderTrackBg", BackgroundTransparency = 0.25 })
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
		fill.BackgroundTransparency = 0
		Themes.Bind(fill, {
			BackgroundColor3 = function(t)
				return t.IsLight and Color3.fromRGB(0, 122, 255) or Color3.fromRGB(10, 132, 255)
			end,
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

		renderFn = function()
			local alpha = math.clamp((self.Value - minVal) / (maxVal - minVal), 0, 1)
			local trackW = fillTrack.AbsoluteSize.X
			valueLbl.Text = formatNum(self.Value, rounding) .. suffix
			if trackW > knobSize then
				fill.Size = UDim2.new(0, math.round(knobSize + alpha * (trackW - knobSize)), 1, 0)
			else
				fill.Size = UDim2.new(math.max(0.08, alpha), 0, 1, 0)
			end
		end

		trove:Connect(fillTrack:GetPropertyChangedSignal("AbsoluteSize"), renderFn)
		attachDrag(hitArea, function(posX)
			local absPos = capsule.AbsolutePosition.X + (knobSize * 0.5)
			local usableW = capsule.AbsoluteSize.X - knobSize
			if usableW <= 1 then return nil end
			return math.clamp((posX - absPos) / usableW, 0, 1)
		end)
	else
		-- Monochrome Native macOS Linear Slider (plain or with tick marks)
		local areaTop = hasDesc and 34 or 20
		local areaH = tickMarks and 25 or 18
		local sliderArea = InstanceUtil.Create("Frame", {
			Name = "LinearSliderArea",
			Position = UDim2.new(0, 0, 0, areaTop),
			Size = UDim2.new(1, 0, 0, areaH),
			BackgroundTransparency = 1,
			ZIndex = 23,
			Parent = row,
		})

		local knobW, knobH = 18, 14
		local padX = knobW * 0.5
		local trackCenterY = 8

		local track = InstanceUtil.Create("Frame", {
			Name = "LinearTrack",
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 0, 0, trackCenterY),
			Size = UDim2.new(1, 0, 0, 4),
			ClipsDescendants = true,
			BorderSizePixel = 0,
			ZIndex = 24,
			Parent = sliderArea,
		})
		InstanceUtil.AddCorner(track, 999)
		Themes.Bind(track, { BackgroundColor3 = "SliderTrackBg", BackgroundTransparency = 0.22 })

		local fill = InstanceUtil.Create("Frame", {
			Name = "LinearFill",
			Size = UDim2.new(0.5, 0, 1, 0),
			BorderSizePixel = 0,
			ZIndex = 25,
			Parent = track,
		})
		InstanceUtil.AddCorner(fill, 999)
		fill.BackgroundTransparency = 0
		Themes.Bind(fill, {
			BackgroundColor3 = function(t)
				return t.IsLight and Color3.fromRGB(0, 122, 255) or Color3.fromRGB(10, 132, 255)
			end,
		})

		local knob = InstanceUtil.Create("Frame", {
			Name = "LinearKnob",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0, trackCenterY),
			Size = UDim2.new(0, knobW, 0, knobH),
			BorderSizePixel = 0,
			ZIndex = 27,
			Parent = sliderArea,
		})
		InstanceUtil.AddCorner(knob, 999)
		Themes.Bind(knob, { BackgroundColor3 = "KnobColor" })
		InstanceUtil.AddStroke(knob, Color3.new(0, 0, 0), 1, 0.82)
		InstanceUtil.Create("UIGradient", {
			Rotation = 90,
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(224, 226, 232)),
			}),
			Parent = knob,
		})
		local knobScale = InstanceUtil.Create("UIScale", { Scale = 1, Parent = knob })

		local tickDots = {}
		if tickMarks then
			local tickCount = math.max(ticks or 9, 2)
			local tickRail = InstanceUtil.Create("Frame", {
				Name = "TickRail",
				Position = UDim2.new(0, padX, 0, 18),
				Size = UDim2.new(1, -knobW, 0, 4),
				BackgroundTransparency = 1,
				ZIndex = 24,
				Parent = sliderArea,
			})
			for i = 1, tickCount do
				local a = (i - 1) / (tickCount - 1)
				local dot = InstanceUtil.Create("Frame", {
					Name = "Tick_" .. i,
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.new(a, 0, 0.5, 0),
					Size = UDim2.new(0, 2.5, 0, 2.5),
					BorderSizePixel = 0,
					ZIndex = 24,
					Parent = tickRail,
				})
				InstanceUtil.AddCorner(dot, 99)
				tickDots[i] = { frame = dot, alpha = a }
			end
		end

		local hitArea = InstanceUtil.Create("TextButton", {
			Name = "HitArea",
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			Text = "",
			AutoButtonColor = false,
			ZIndex = 28,
			Parent = sliderArea,
		})

		renderFn = function()
			local theme = Themes.Get()
			local alpha = math.clamp((self.Value - minVal) / (maxVal - minVal), 0, 1)
			local totalW = sliderArea.AbsoluteSize.X
			local usableW = math.max(totalW - knobW, 1)
			local centerX = padX + alpha * usableW

			valueLbl.Text = formatNum(self.Value, rounding) .. suffix
			if typeof(cfg.Color) == "Color3" then
				fill.BackgroundColor3 = cfg.Color
			elseif cfg.Color == "Monochrome" then
				fill.BackgroundColor3 = theme.SliderFill
			else
				fill.BackgroundColor3 = theme.IsLight and Color3.fromRGB(0, 122, 255) or Color3.fromRGB(10, 132, 255)
			end
			fill.Size = UDim2.new(0, math.max(math.round(centerX), 5), 1, 0)
			knob.Position = UDim2.new(0, math.round(centerX), 0, trackCenterY)

			for _, item in ipairs(tickDots) do
				local passed = item.alpha <= alpha + 0.001
				item.frame.BackgroundColor3 = passed and theme.TextSecondary or theme.TextMuted
				item.frame.BackgroundTransparency = passed and 0.15 or 0.45
			end
		end

		trove:Connect(hitArea.MouseEnter, function()
			Spring.Tween(knobScale, { Scale = 1.08 }, "Fast")
		end)
		trove:Connect(hitArea.MouseLeave, function()
			Spring.Tween(knobScale, { Scale = 1 }, "Fast")
		end)
		trove:Connect(sliderArea:GetPropertyChangedSignal("AbsoluteSize"), renderFn)

		attachDrag(hitArea, function(posX)
			local usableW = sliderArea.AbsoluteSize.X - knobW
			if usableW <= 1 then return nil end
			return math.clamp((posX - (sliderArea.AbsolutePosition.X + padX)) / usableW, 0, 1)
		end)
	end

	trove:Add(Themes.OnChanged(renderFn))
	renderFn()
	task.defer(renderFn)

	section:AttachRow(row, {
		Title = title,
		Description = desc or "",
		Kind = "Slider",
	})
	return self
end

return Slider
