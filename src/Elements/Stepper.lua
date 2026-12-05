--!nocheck
-- Elements/Stepper.lua: 1:1 macOS System Settings NSStepper (value badge + joined [ - | + ] capsule)

local TextService = game:GetService("TextService")
local UserInputService = game:GetService("UserInputService")

local InstanceUtil = require("Utils/Instance")
local Pointer = require("Utils/Pointer")
local Themes = require("Themes/Themes")
local Spring = require("Motion/Spring")
local Signal = require("Core/Signal")

local Stepper = {}
Stepper.__index = Stepper

local function inferRounding(stepVal, minVal, defaultVal)
	local best = 0
	for _, n in ipairs({ stepVal, minVal, defaultVal }) do
		local s = tostring(n)
		local dot = string.find(s, ".", 1, true)
		if dot then
			best = math.max(best, #s - dot)
		end
	end
	return math.clamp(best, 0, 4)
end

local function roundPrecision(val, rounding)
	if not rounding or rounding <= 0 then
		return math.round(val)
	end
	local factor = 10 ^ rounding
	return math.round(val * factor) / factor
end

local function formatNumber(val, rounding)
	local rounded = roundPrecision(val, rounding)
	if math.abs(rounded) < 1e-9 then
		rounded = 0
	end
	if not rounding or rounding <= 0 then
		return tostring(math.round(rounded))
	end
	local formatted = string.format("%." .. tostring(rounding) .. "f", rounded)
	return formatted
end

function Stepper.New(section, cfg, flag)
	cfg = cfg or {}
	local title = tostring(cfg.Title or cfg.Name or "Stepper")
	local desc = cfg.Description and tostring(cfg.Description) or nil

	local minVal = tonumber(cfg.Min)
	if minVal == nil then
		minVal = 0
	end
	local maxVal = tonumber(cfg.Max)
	if maxVal == nil then
		maxVal = 100
	end
	if maxVal < minVal then
		maxVal = minVal
	end

	local stepVal = math.abs(tonumber(cfg.Step or cfg.Increment) or 1)
	if stepVal <= 0 then
		stepVal = 1
	end

	local defaultRaw = tonumber(cfg.Default)
	if defaultRaw == nil then
		defaultRaw = math.clamp(0, minVal, maxVal)
	end
	local rounding = cfg.Rounding ~= nil and math.max(0, math.floor(tonumber(cfg.Rounding) or 0))
		or inferRounding(stepVal, minVal, defaultRaw)

	local prefix = cfg.Prefix and tostring(cfg.Prefix) or ""
	local suffix = cfg.Suffix and tostring(cfg.Suffix) or ""
	local wrap = cfg.Wrap == true

	local initialVal = roundPrecision(math.clamp(defaultRaw, minVal, maxVal), rounding)

	local hasDesc = desc ~= nil and desc ~= ""
	local rowH = hasDesc and 52 or 40

	local minSample = prefix .. formatNumber(minVal, rounding) .. suffix
	local maxSample = prefix .. formatNumber(maxVal, rounding) .. suffix
	local minBounds = TextService:GetTextSize(minSample, 12, Enum.Font.GothamSemibold, Vector2.new(200, 24))
	local maxBounds = TextService:GetTextSize(maxSample, 12, Enum.Font.GothamSemibold, Vector2.new(200, 24))
	local widestText = math.max(minBounds.X, maxBounds.X)
	local valueBoxW = math.clamp(math.ceil(widestText) + 18, 40, 118)
	local capsuleW = 58
	local gapW = 8
	local totalRightW = valueBoxW + gapW + capsuleW

	local row = InstanceUtil.Create("Frame", {
		Name = "Stepper_" .. tostring(flag or title),
		Size = UDim2.new(1, 0, 0, rowH),
		BackgroundTransparency = 1,
		ZIndex = 22,
	})
	InstanceUtil.AddPadding(row, 8, 12, 8, 12)

	local textLimitW = -(totalRightW + 14)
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
		Size = UDim2.new(0, totalRightW, 0, 24),
		BackgroundTransparency = 1,
		ZIndex = 23,
		Parent = row,
	})

	-- Value badge matching macOS ValuePill styling
	local valuePill = InstanceUtil.Create("Frame", {
		Name = "ValuePill",
		Position = UDim2.new(0, 0, 0, 0),
		Size = UDim2.new(0, valueBoxW, 0, 24),
		BorderSizePixel = 0,
		ZIndex = 23,
		Parent = rightControls,
	})
	InstanceUtil.AddCorner(valuePill, 6)
	Themes.Bind(valuePill, {
		BackgroundColor3 = "ValuePillBg",
		BackgroundTransparency = "ValuePillTransparency",
	})
	local pillStroke = InstanceUtil.AddStroke(valuePill, Color3.new(1, 1, 1), 1, 0.78)
	Themes.Bind(pillStroke, { Color = "Hairline" })

	local valueLbl = InstanceUtil.Create("TextLabel", {
		Name = "ValueLabel",
		Size = UDim2.new(1, -8, 1, 0),
		Position = UDim2.new(0, 4, 0, 0),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamSemibold,
		Text = prefix .. formatNumber(initialVal, rounding) .. suffix,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 24,
		Parent = valuePill,
	})
	Themes.Bind(valueLbl, { TextColor3 = "TextPrimary" })

	-- Joined macOS Stepper Capsule [ - | + ]
	local capsule = InstanceUtil.Create("Frame", {
		Name = "StepperCapsule",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.new(0, capsuleW, 0, 24),
		ClipsDescendants = true,
		BorderSizePixel = 0,
		ZIndex = 23,
		Parent = rightControls,
	})
	InstanceUtil.AddCorner(capsule, 6)
	Themes.Bind(capsule, {
		BackgroundColor3 = "ControlBg",
		BackgroundTransparency = "ControlTransparency",
	})
	local capStroke = InstanceUtil.AddStroke(capsule, Color3.new(1, 1, 1), 1, 0.72)
	Themes.Bind(capStroke, { Color = "Hairline" })

	local midDivider = InstanceUtil.Create("Frame", {
		Name = "Divider",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		Size = UDim2.new(0, 1, 0, 14),
		BorderSizePixel = 0,
		ZIndex = 25,
		Parent = capsule,
	})
	Themes.Bind(midDivider, {
		BackgroundColor3 = "RowDivider",
		BackgroundTransparency = "RowDividerTrans",
	})

	local decBtn = InstanceUtil.Create("TextButton", {
		Name = "DecrementButton",
		Position = UDim2.new(0, 0, 0, 0),
		Size = UDim2.new(0.5, 0, 1, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 24,
		Parent = capsule,
	})
	Pointer.Bind(decBtn, "PointingHand")

	local decHoverBg = InstanceUtil.Create("Frame", {
		Name = "HoverFill",
		Position = UDim2.new(0, 2, 0, 2),
		Size = UDim2.new(1, -3, 1, -4),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 24,
		Parent = decBtn,
	})
	InstanceUtil.AddCorner(decHoverBg, 5)

	local decBar = InstanceUtil.Create("Frame", {
		Name = "MinusBar",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		Size = UDim2.new(0, 9, 0, 1.8),
		BorderSizePixel = 0,
		ZIndex = 25,
		Parent = decBtn,
	})
	InstanceUtil.AddCorner(decBar, 1)

	local incBtn = InstanceUtil.Create("TextButton", {
		Name = "IncrementButton",
		Position = UDim2.new(0.5, 0, 0, 0),
		Size = UDim2.new(0.5, 0, 1, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 24,
		Parent = capsule,
	})
	Pointer.Bind(incBtn, "PointingHand")

	local incHoverBg = InstanceUtil.Create("Frame", {
		Name = "HoverFill",
		Position = UDim2.new(0, 1, 0, 2),
		Size = UDim2.new(1, -3, 1, -4),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 24,
		Parent = incBtn,
	})
	InstanceUtil.AddCorner(incHoverBg, 5)

	local incHBar = InstanceUtil.Create("Frame", {
		Name = "PlusH",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		Size = UDim2.new(0, 9, 0, 1.8),
		BorderSizePixel = 0,
		ZIndex = 25,
		Parent = incBtn,
	})
	InstanceUtil.AddCorner(incHBar, 1)

	local incVBar = InstanceUtil.Create("Frame", {
		Name = "PlusV",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		Size = UDim2.new(0, 1.8, 0, 9),
		BorderSizePixel = 0,
		ZIndex = 25,
		Parent = incBtn,
	})
	InstanceUtil.AddCorner(incVBar, 1)

	local changedSignal = Signal.new()
	local self = setmetatable({
		Flag = flag,
		Value = initialVal,
		Min = minVal,
		Max = maxVal,
		Step = stepVal,
		Rounding = rounding,
		Prefix = prefix,
		Suffix = suffix,
		Wrap = wrap,
		Callback = cfg.Callback,
		Changed = changedSignal,
		Instance = row,
	}, Stepper)

	local decHovered = false
	local incHovered = false
	local holdToken = 0

	local function canDec()
		return self.Wrap or (self.Value > self.Min + 1e-9)
	end

	local function canInc()
		return self.Wrap or (self.Value < self.Max - 1e-9)
	end

	local function refreshVisuals()
		local theme = Themes.Get()
		valueLbl.Text = self.Prefix .. formatNumber(self.Value, self.Rounding) .. self.Suffix

		local decEnabled = canDec()
		local incEnabled = canInc()

		local decColor = decEnabled and theme.TextPrimary or theme.TextMuted
		decBar.BackgroundColor3 = decColor
		decBar.BackgroundTransparency = decEnabled and 0 or 0.55

		local incColor = incEnabled and theme.TextPrimary or theme.TextMuted
		incHBar.BackgroundColor3 = incColor
		incVBar.BackgroundColor3 = incColor
		incHBar.BackgroundTransparency = incEnabled and 0 or 0.55
		incVBar.BackgroundTransparency = incEnabled and 0 or 0.55

		decHoverBg.BackgroundColor3 = theme.ControlHover
		if decHovered and decEnabled then
			Spring.Tween(decHoverBg, { BackgroundTransparency = 0.08 }, "Fast")
		else
			Spring.Tween(decHoverBg, { BackgroundTransparency = 1 }, "Fast")
		end

		incHoverBg.BackgroundColor3 = theme.ControlHover
		if incHovered and incEnabled then
			Spring.Tween(incHoverBg, { BackgroundTransparency = 0.08 }, "Fast")
		else
			Spring.Tween(incHoverBg, { BackgroundTransparency = 1 }, "Fast")
		end
	end

	local function pulseHalf(btn, iconParts)
		for _, p in ipairs(iconParts) do
			Spring.Tween(p, { BackgroundTransparency = 0.45 }, "Fast")
		end
		task.delay(0.08, function()
			if btn.Parent then
				refreshVisuals()
			end
		end)
	end

	function self:SetValue(val, silent)
		local n = tonumber(val)
		if not n then
			return
		end
		if self.Wrap then
			if n < self.Min - 1e-9 then
				n = self.Max
			elseif n > self.Max + 1e-9 then
				n = self.Min
			end
		end
		n = roundPrecision(math.clamp(n, self.Min, self.Max), self.Rounding)
		if math.abs(n - self.Value) < 1e-9 and not silent then
			refreshVisuals()
			return
		end
		self.Value = n
		refreshVisuals()
		if not silent then
			changedSignal:Fire(self.Value)
			if type(self.Callback) == "function" then
				task.spawn(self.Callback, self.Value)
			end
		end
	end

	function self:Set(val, silent)
		return self:SetValue(val, silent)
	end

	function self:GetValue()
		return self.Value
	end

	function self:Get()
		return self.Value
	end

	function self:StepDown()
		if not canDec() then
			return false
		end
		local nextVal = self.Value - self.Step
		if self.Wrap and nextVal < self.Min - 1e-9 then
			nextVal = self.Max
		end
		self:SetValue(nextVal, false)
		pulseHalf(decBtn, { decBar })
		return true
	end

	function self:StepUp()
		if not canInc() then
			return false
		end
		local nextVal = self.Value + self.Step
		if self.Wrap and nextVal > self.Max + 1e-9 then
			nextVal = self.Min
		end
		self:SetValue(nextVal, false)
		pulseHalf(incBtn, { incHBar, incVBar })
		return true
	end

	function self:SetLimits(newMin, newMax)
		self.Min = tonumber(newMin) or self.Min
		self.Max = math.max(self.Min, tonumber(newMax) or self.Max)
		self:SetValue(self.Value, true)
	end

	function self:SetTitle(newTitle)
		titleLbl.Text = tostring(newTitle)
	end

	function self:SetDescription(newDesc)
		if descLbl then
			descLbl.Text = tostring(newDesc or "")
		end
	end

	function self:OnChanged(fn)
		return changedSignal:Connect(fn)
	end

	local function startHold(stepFn)
		holdToken += 1
		local myToken = holdToken
		stepFn()
		task.spawn(function()
			task.wait(0.42)
			while holdToken == myToken and row.Parent do
				if not stepFn() then
					break
				end
				task.wait(0.085)
			end
		end)
	end

	local function stopHold()
		holdToken += 1
	end

	local trove = section.Window.Trove
	trove:Add(changedSignal)
	trove:Add(Themes.OnChanged(refreshVisuals))

	trove:Connect(decBtn.MouseEnter, function()
		decHovered = true
		refreshVisuals()
	end)
	trove:Connect(decBtn.MouseLeave, function()
		decHovered = false
		stopHold()
		refreshVisuals()
	end)
	trove:Connect(decBtn.InputBegan, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			startHold(function()
				return self:StepDown()
			end)
		end
	end)

	trove:Connect(incBtn.MouseEnter, function()
		incHovered = true
		refreshVisuals()
	end)
	trove:Connect(incBtn.MouseLeave, function()
		incHovered = false
		stopHold()
		refreshVisuals()
	end)
	trove:Connect(incBtn.InputBegan, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			startHold(function()
				return self:StepUp()
			end)
		end
	end)

	trove:Connect(UserInputService.InputEnded, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			stopHold()
		end
	end)

	refreshVisuals()
	section:AttachRow(row, {
		Title = title,
		Description = desc or "",
		Kind = "Stepper",
	})
	return self
end

return Stepper
