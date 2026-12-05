--!nocheck
-- Elements/ColorPicker.lua: 1:1 macOS Color Well + NSMenu HSV/Alpha Popover (Standalone & Inline Accessory)

local UserInputService = game:GetService("UserInputService")

local InstanceUtil = require("Utils/Instance")
local Pointer = require("Utils/Pointer")
local Themes = require("Themes/Themes")
local GlassSurface = require("Glass/GlassSurface")
local Spring = require("Motion/Spring")
local Signal = require("Core/Signal")

local ColorPicker = {}
ColorPicker.__index = ColorPicker

local function colorToHex(c3)
	local r = math.clamp(math.round(c3.R * 255), 0, 255)
	local g = math.clamp(math.round(c3.G * 255), 0, 255)
	local b = math.clamp(math.round(c3.B * 255), 0, 255)
	return string.format("#%02X%02X%02X", r, g, b)
end

local function parseHex(str)
	if type(str) ~= "string" then
		return nil
	end
	local clean = str:gsub("#", ""):gsub("%s+", "")
	if #clean ~= 6 or not clean:match("^[0-9a-fA-F]+$") then
		return nil
	end
	local r = tonumber(string.sub(clean, 1, 2), 16)
	local g = tonumber(string.sub(clean, 3, 4), 16)
	local b = tonumber(string.sub(clean, 5, 6), 16)
	if r and g and b then
		return Color3.fromRGB(r, g, b)
	end
	return nil
end

function ColorPicker.CreateWidget(section, parent, cfg, flag)
	cfg = cfg or {}
	local inline = cfg.Inline == true
	local showAlpha = cfg.Alpha ~= false
	local initialColor = typeof(cfg.Default) == "Color3" and cfg.Default or Color3.fromRGB(235, 235, 240)
	local initialAlpha = math.clamp(tonumber(cfg.Transparency) or 0, 0, 1)
	local layoutOrder = tonumber(cfg.LayoutOrder) or 30

	local h, s, v = Color3.toHSV(initialColor)
	local triggerW = inline and 24 or 90

	local trigger = InstanceUtil.Create("TextButton", {
		Name = "ColorTrigger_" .. tostring(flag or "Color"),
		Size = UDim2.new(0, triggerW, 0, 22),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		LayoutOrder = layoutOrder,
		ZIndex = 24,
		Parent = parent,
	})
	Pointer.Bind(trigger, "PointingHand")

	local hexLabel = nil
	if not inline then
		hexLabel = InstanceUtil.Create("TextLabel", {
			Name = "HexReadout",
			Position = UDim2.new(0, 0, 0, 0),
			Size = UDim2.new(1, -28, 1, 0),
			BackgroundTransparency = 1,
			Font = Enum.Font.Gotham,
			Text = colorToHex(initialColor),
			TextSize = 11.5,
			TextXAlignment = Enum.TextXAlignment.Right,
			ZIndex = 24,
			Parent = trigger,
		})
		Themes.Bind(hexLabel, { TextColor3 = "TextMuted" })
	end

	local swatch = InstanceUtil.Create("Frame", {
		Name = "ColorSwatch",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.new(0, 20, 0, 20),
		BackgroundColor3 = initialColor,
		BackgroundTransparency = initialAlpha * 0.65,
		BorderSizePixel = 0,
		ZIndex = 25,
		Parent = trigger,
	})
	InstanceUtil.AddCorner(swatch, 10)
	local swatchStroke = InstanceUtil.AddStroke(swatch, Color3.new(1, 1, 1), 1, 0.45)
	Themes.Bind(swatchStroke, { Color = "Hairline" })

	local changedSignal = Signal.new()
	local activePopover = nil
	local popConns = {}
	local syncPopoverUI = nil

	local self = setmetatable({
		Flag = flag,
		Value = initialColor,
		Alpha = initialAlpha,
		H = h,
		S = s,
		V = v,
		Callback = cfg.Callback,
		Changed = changedSignal,
		Instance = trigger,
	}, ColorPicker)

	local function closePopover()
		section.Window.WindowDragLocked = false
		for _, conn in ipairs(popConns) do
			pcall(function()
				conn:Disconnect()
			end)
		end
		table.clear(popConns)
		syncPopoverUI = nil
		if activePopover and activePopover.Parent then
			activePopover:Destroy()
		end
		activePopover = nil
	end

	local function updateTrigger()
		swatch.BackgroundColor3 = self.Value
		swatch.BackgroundTransparency = self.Alpha * 0.65
		if hexLabel then
			hexLabel.Text = colorToHex(self.Value)
		end
	end

	local function commitColor(silent)
		self.Value = Color3.fromHSV(self.H, self.S, self.V)
		updateTrigger()
		if syncPopoverUI then
			syncPopoverUI()
		end
		if not silent then
			changedSignal:Fire(self.Value, self.Alpha)
			if type(self.Callback) == "function" then
				task.spawn(self.Callback, self.Value, self.Alpha)
			end
		end
	end

	function self:GetValue()
		return self.Value, self.Alpha
	end

	function self:GetHex()
		return colorToHex(self.Value)
	end

	function self:SetValue(newColor, newAlpha, silent)
		if typeof(newColor) == "Color3" then
			local nh, ns, nv = Color3.toHSV(newColor)
			self.H = nh
			self.S = ns
			self.V = nv
			self.Value = newColor
		end
		if type(newAlpha) == "number" then
			self.Alpha = math.clamp(newAlpha, 0, 1)
		end
		commitColor(silent)
	end

	function self:OnChanged(fn)
		return changedSignal:Connect(fn)
	end

	local function openPopover()
		closePopover()
		local window = section.Window
		window:SetActivePopover(closePopover)

		local overlay = window.OverlayLayer
		local origin = overlay.AbsolutePosition
		local overlaySize = overlay.AbsoluteSize
		local tPos = trigger.AbsolutePosition
		local tSize = trigger.AbsoluteSize

		local popW = 220
		local popH = showAlpha and 236 or 212
		local targetX = math.clamp((tPos.X - origin.X) + tSize.X - popW, 8, math.max(8, overlaySize.X - popW - 8))
		local targetY = (tPos.Y - origin.Y) + tSize.Y + 6
		if targetY + popH > overlaySize.Y - 12 then
			targetY = math.max(12, (tPos.Y - origin.Y) - popH - 6)
		end

		local holder = InstanceUtil.Create("Frame", {
			Name = "ColorPickerPopoverHolder",
			Position = UDim2.new(0, targetX, 0, targetY),
			Size = UDim2.new(0, popW, 0, popH),
			BackgroundTransparency = 1,
			ZIndex = 548,
			Parent = overlay,
		})
		Pointer.RegisterSurface(holder)
		activePopover = holder

		local pop = InstanceUtil.Create("Frame", {
			Name = "ColorPickerPopover",
			Size = UDim2.new(1, 0, 1, 0),
			ClipsDescendants = true,
			Active = true,
			ZIndex = 550,
			Parent = holder,
		})
		GlassSurface.AddShadow(pop, { Blur = 22, OffsetY = 6, Transparency = 0.56, LightTransparency = 0.76 })
		InstanceUtil.AddCorner(pop, 10)
		Themes.Bind(pop, {
			BackgroundColor3 = "PopoverBg",
			BackgroundTransparency = "PopoverTransparency",
		})
		local popStroke = InstanceUtil.AddStroke(pop, Color3.new(1, 1, 1), 1, 0.72)
		Themes.Bind(popStroke, { Color = "Hairline" })
		InstanceUtil.AddPadding(pop, 12, 12, 12, 12)
		local popScale = InstanceUtil.Create("UIScale", { Scale = 0.96, Parent = holder })
		Spring.Tween(popScale, { Scale = 1 }, "Fast")

		local theme = Themes.Get()

		-- 1. Saturation / Value Canvas
		local svFrame = InstanceUtil.Create("Frame", {
			Name = "SVCanvas",
			Position = UDim2.new(0, 0, 0, 0),
			Size = UDim2.new(1, 0, 0, 122),
			BackgroundColor3 = Color3.fromHSV(self.H, 1, 1),
			BorderSizePixel = 0,
			ClipsDescendants = true,
			ZIndex = 552,
			Parent = pop,
		})
		Pointer.Bind(svFrame, "Crosshair")
		InstanceUtil.AddCorner(svFrame, 6)
		InstanceUtil.AddStroke(svFrame, theme.Hairline, 1, 0.65)

		local satOverlay = InstanceUtil.Create("Frame", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BorderSizePixel = 0,
			ZIndex = 553,
			Parent = svFrame,
		})
		InstanceUtil.Create("UIGradient", {
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(1, 1),
			}),
			Parent = satOverlay,
		})

		local valOverlay = InstanceUtil.Create("Frame", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundColor3 = Color3.new(0, 0, 0),
			BorderSizePixel = 0,
			ZIndex = 554,
			Parent = svFrame,
		})
		InstanceUtil.Create("UIGradient", {
			Rotation = 90,
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(1, 0),
			}),
			Parent = valOverlay,
		})

		local svKnob = InstanceUtil.Create("Frame", {
			Name = "SVKnob",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(self.S, 0, 1 - self.V, 0),
			Size = UDim2.new(0, 12, 0, 12),
			BackgroundTransparency = 1,
			ZIndex = 556,
			Parent = svFrame,
		})
		InstanceUtil.AddCorner(svKnob, 6)
		InstanceUtil.AddStroke(svKnob, Color3.new(1, 1, 1), 2, 0.05)

		-- 2. Rainbow Hue Track
		local hueBar = InstanceUtil.Create("Frame", {
			Name = "HueBar",
			Position = UDim2.new(0, 0, 0, 132),
			Size = UDim2.new(1, 0, 0, 14),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BorderSizePixel = 0,
			ZIndex = 552,
			Parent = pop,
		})
		Pointer.Bind(hueBar, "OpenHand")
		InstanceUtil.AddCorner(hueBar, 7)
		InstanceUtil.Create("UIGradient", {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 0, 0)),
				ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255, 255, 0)),
				ColorSequenceKeypoint.new(0.33, Color3.fromRGB(0, 255, 0)),
				ColorSequenceKeypoint.new(0.50, Color3.fromRGB(0, 255, 255)),
				ColorSequenceKeypoint.new(0.67, Color3.fromRGB(0, 0, 255)),
				ColorSequenceKeypoint.new(0.83, Color3.fromRGB(255, 0, 255)),
				ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 0, 0)),
			}),
			Parent = hueBar,
		})

		local hueKnob = InstanceUtil.Create("Frame", {
			Name = "HueKnob",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(self.H, 0, 0.5, 0),
			Size = UDim2.new(0, 14, 0, 14),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BorderSizePixel = 0,
			ZIndex = 554,
			Parent = hueBar,
		})
		InstanceUtil.AddCorner(hueKnob, 7)
		InstanceUtil.AddStroke(hueKnob, Color3.new(0, 0, 0), 1, 0.55)

		-- 3. Optional Transparency Bar (left = solid 0% trans, right = clear 100% trans)
		local alphaBar, alphaFill, alphaKnob, alphaPctLbl = nil, nil, nil, nil
		if showAlpha then
			alphaBar = InstanceUtil.Create("Frame", {
				Name = "AlphaBar",
				Position = UDim2.new(0, 0, 0, 154),
				Size = UDim2.new(1, 0, 0, 14),
				BackgroundColor3 = theme.ControlBg,
				BorderSizePixel = 0,
				ZIndex = 552,
				Parent = pop,
			})
			Pointer.Bind(alphaBar, "OpenHand")
			InstanceUtil.AddCorner(alphaBar, 7)
			alphaFill = InstanceUtil.Create("Frame", {
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundColor3 = self.Value,
				BorderSizePixel = 0,
				ZIndex = 553,
				Parent = alphaBar,
			})
			InstanceUtil.AddCorner(alphaFill, 7)
			InstanceUtil.Create("UIGradient", {
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0),
					NumberSequenceKeypoint.new(1, 1),
				}),
				Parent = alphaFill,
			})
			alphaKnob = InstanceUtil.Create("Frame", {
				Name = "AlphaKnob",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(self.Alpha, 0, 0.5, 0),
				Size = UDim2.new(0, 14, 0, 14),
				BackgroundColor3 = Color3.new(1, 1, 1),
				BorderSizePixel = 0,
				ZIndex = 554,
				Parent = alphaBar,
			})
			InstanceUtil.AddCorner(alphaKnob, 7)
			InstanceUtil.AddStroke(alphaKnob, Color3.new(0, 0, 0), 1, 0.55)
		end

		-- 4. Bottom Hex Input + Preview
		local hexY = showAlpha and 178 or 154
		local preview = InstanceUtil.Create("Frame", {
			Name = "PreviewDot",
			Position = UDim2.new(0, 0, 0, hexY + 3),
			Size = UDim2.new(0, 20, 0, 20),
			BackgroundColor3 = self.Value,
			BorderSizePixel = 0,
			ZIndex = 553,
			Parent = pop,
		})
		InstanceUtil.AddCorner(preview, 10)
		InstanceUtil.AddStroke(preview, theme.Hairline, 1, 0.55)

		local hexBoxWrap = InstanceUtil.Create("Frame", {
			Position = UDim2.new(0, 28, 0, hexY),
			Size = UDim2.new(1, showAlpha and -72 or -28, 0, 26),
			BackgroundColor3 = theme.SearchBg,
			BackgroundTransparency = theme.SearchTrans,
			BorderSizePixel = 0,
			ZIndex = 552,
			Parent = pop,
		})
		InstanceUtil.AddCorner(hexBoxWrap, 6)
		InstanceUtil.AddStroke(hexBoxWrap, theme.Hairline, 1, 0.72)

		local hexBox = InstanceUtil.Create("TextBox", {
			Name = "HexInputBox",
			Position = UDim2.new(0, 8, 0, 0),
			Size = UDim2.new(1, -16, 1, 0),
			BackgroundTransparency = 1,
			Font = Enum.Font.GothamMedium,
			Text = colorToHex(self.Value),
			TextSize = 11.5,
			TextColor3 = theme.TextPrimary,
			TextXAlignment = Enum.TextXAlignment.Left,
			ClearTextOnFocus = false,
			ZIndex = 553,
			Parent = hexBoxWrap,
		})
		Pointer.Bind(hexBox, "IBeam")

		if showAlpha then
			alphaPctLbl = InstanceUtil.Create("TextLabel", {
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, 0, 0, hexY),
				Size = UDim2.new(0, 40, 0, 26),
				BackgroundTransparency = 1,
				Font = Enum.Font.Gotham,
				Text = string.format("%d%%", math.round((1 - self.Alpha) * 100)),
				TextSize = 11,
				TextColor3 = theme.TextMuted,
				TextXAlignment = Enum.TextXAlignment.Right,
				ZIndex = 553,
				Parent = pop,
			})
		end

		syncPopoverUI = function()
			svFrame.BackgroundColor3 = Color3.fromHSV(self.H, 1, 1)
			svKnob.Position = UDim2.new(self.S, 0, 1 - self.V, 0)
			hueKnob.Position = UDim2.new(self.H, 0, 0.5, 0)
			preview.BackgroundColor3 = self.Value
			if not hexBox:IsFocused() then
				hexBox.Text = colorToHex(self.Value)
			end
			if alphaBar and alphaFill and alphaKnob and alphaPctLbl then
				alphaFill.BackgroundColor3 = self.Value
				alphaKnob.Position = UDim2.new(self.Alpha, 0, 0.5, 0)
				alphaPctLbl.Text = string.format("%d%%", math.round((1 - self.Alpha) * 100))
			end
		end

		local dragTarget = nil -- "sv" | "hue" | "alpha"
		local function updateFromPointer(pos)
			if dragTarget == "sv" then
				local rx = math.clamp((pos.X - svFrame.AbsolutePosition.X) / math.max(1, svFrame.AbsoluteSize.X), 0, 1)
				local ry = math.clamp((pos.Y - svFrame.AbsolutePosition.Y) / math.max(1, svFrame.AbsoluteSize.Y), 0, 1)
				self.S = rx
				self.V = 1 - ry
				commitColor(false)
			elseif dragTarget == "hue" then
				local rx = math.clamp((pos.X - hueBar.AbsolutePosition.X) / math.max(1, hueBar.AbsoluteSize.X), 0, 1)
				self.H = rx
				commitColor(false)
			elseif dragTarget == "alpha" and alphaBar then
				local rx = math.clamp((pos.X - alphaBar.AbsolutePosition.X) / math.max(1, alphaBar.AbsoluteSize.X), 0, 1)
				self.Alpha = rx
				commitColor(false)
			end
		end

		local function beginDrag(modeName, input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragTarget = modeName
				window.WindowDragLocked = true
				updateFromPointer(input.Position)
			end
		end

		table.insert(popConns, svFrame.InputBegan:Connect(function(input)
			beginDrag("sv", input)
		end))
		table.insert(popConns, hueBar.InputBegan:Connect(function(input)
			beginDrag("hue", input)
		end))
		if alphaBar then
			table.insert(popConns, alphaBar.InputBegan:Connect(function(input)
				beginDrag("alpha", input)
			end))
		end
		table.insert(popConns, UserInputService.InputChanged:Connect(function(input)
			if dragTarget and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
				updateFromPointer(input.Position)
			end
		end))
		table.insert(popConns, UserInputService.InputEnded:Connect(function(input)
			if dragTarget and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
				dragTarget = nil
				window.WindowDragLocked = false
			end
		end))
		table.insert(popConns, hexBox.FocusLost:Connect(function()
			local parsed = parseHex(hexBox.Text)
			if parsed then
				self:SetValue(parsed, self.Alpha, false)
			else
				hexBox.Text = colorToHex(self.Value)
			end
		end))
		-- Dismiss when clicking outside popover and trigger
		table.insert(popConns, UserInputService.InputBegan:Connect(function(input)
			if input.UserInputType ~= Enum.UserInputType.MouseButton1 then
				return
			end
			if dragTarget then
				return
			end
			local p = input.Position
			local inPop = p.X >= holder.AbsolutePosition.X and p.X <= holder.AbsolutePosition.X + holder.AbsoluteSize.X
				and p.Y >= holder.AbsolutePosition.Y and p.Y <= holder.AbsolutePosition.Y + holder.AbsoluteSize.Y
			local inTrig = p.X >= trigger.AbsolutePosition.X and p.X <= trigger.AbsolutePosition.X + trigger.AbsoluteSize.X
				and p.Y >= trigger.AbsolutePosition.Y and p.Y <= trigger.AbsolutePosition.Y + trigger.AbsoluteSize.Y
			if not inPop and not inTrig then
				closePopover()
			end
		end))
	end

	local trove = section.Window.Trove
	trove:Add(changedSignal)
	trove:Add(closePopover)
	trove:Connect(trigger.MouseButton1Click, function()
		if activePopover then
			closePopover()
		else
			openPopover()
		end
	end)

	if flag and section.Library and section.Library.Options then
		section.Library.Options[flag] = self
	end
	return self
end

function ColorPicker.New(section, cfg, flag)
	cfg = cfg or {}
	local title = tostring(cfg.Title or cfg.Name or "Color")
	local desc = cfg.Description and tostring(cfg.Description) or nil
	local hasDesc = desc ~= nil and desc ~= ""
	local rowH = hasDesc and 52 or 40

	local row = InstanceUtil.Create("Frame", {
		Name = "ColorPicker_" .. tostring(flag or title),
		Size = UDim2.new(1, 0, 0, rowH),
		BackgroundTransparency = 1,
		ZIndex = 22,
	})
	InstanceUtil.AddPadding(row, 8, 12, 8, 12)

	local widget = ColorPicker.CreateWidget(section, row, cfg, flag)
	local trig = widget.Instance
	trig.AnchorPoint = Vector2.new(1, 0.5)
	trig.Position = UDim2.new(1, 0, 0.5, 0)

	local cutW = -(trig.Size.X.Offset + 14)
	local titleLbl = InstanceUtil.Create("TextLabel", {
		Position = UDim2.new(0, 0, 0, hasDesc and 1 or 0),
		Size = UDim2.new(1, cutW, 0, hasDesc and 18 or (rowH - 16)),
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
			Size = UDim2.new(1, cutW, 0, 15),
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

	widget.Row = row
	section:AttachRow(row, {
		Title = title,
		Description = desc or "",
		Kind = "ColorPicker",
	})
	return widget
end

return ColorPicker
