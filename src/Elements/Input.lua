--!nocheck
-- Elements/Input.lua: 1:1 macOS Rounded Text Input Field (Standalone Row & Inline Accessory)

local InstanceUtil = require("Utils/Instance")
local Icons = require("Utils/Icons")
local Pointer = require("Utils/Pointer")
local Themes = require("Themes/Themes")
local Spring = require("Motion/Spring")
local Signal = require("Core/Signal")

local Input = {}
Input.__index = Input

local function sanitizeNumeric(str)
	local out = {}
	local hasDot = false
	for i = 1, #str do
		local ch = string.sub(str, i, i)
		if ch >= "0" and ch <= "9" then
			table.insert(out, ch)
		elseif ch == "-" and #out == 0 then
			table.insert(out, ch)
		elseif ch == "." and not hasDot then
			hasDot = true
			table.insert(out, ch)
		end
	end
	return table.concat(out)
end

function Input.CreateWidget(section, parent, cfg, flag)
	cfg = cfg or {}
	local defaultText = tostring(cfg.Default or "")
	local placeholder = tostring(cfg.Placeholder or "Enter value...")
	local numericOnly = cfg.NumericOnly == true or cfg.Numeric == true
	local finishedOnly = cfg.Finished == true
	local maxLen = tonumber(cfg.MaxLength)
	local width = math.clamp(tonumber(cfg.Width) or 184, 54, 250)
	local layoutOrder = tonumber(cfg.LayoutOrder) or 20

	if numericOnly then
		defaultText = sanitizeNumeric(defaultText)
	end
	if maxLen and #defaultText > maxLen then
		defaultText = string.sub(defaultText, 1, maxLen)
	end

	local wrap = InstanceUtil.Create("Frame", {
		Name = "InputField_" .. tostring(flag or "Input"),
		Size = UDim2.new(0, width, 0, 26),
		BorderSizePixel = 0,
		Active = true,
		LayoutOrder = layoutOrder,
		ZIndex = 23,
		Parent = parent,
	})
	InstanceUtil.AddCorner(wrap, 6)
	Themes.Bind(wrap, {
		BackgroundColor3 = "SearchBg",
		BackgroundTransparency = "SearchTrans",
	})
	local stroke = InstanceUtil.AddStroke(wrap, Color3.new(1, 1, 1), 1, 0.76)
	Themes.Bind(stroke, { Color = "Hairline" })

	local box = InstanceUtil.Create("TextBox", {
		Name = "InputBox",
		Position = UDim2.new(0, 8, 0, 0),
		Size = UDim2.new(1, -26, 1, 0),
		BackgroundTransparency = 1,
		Font = Enum.Font.Gotham,
		PlaceholderText = placeholder,
		Text = defaultText,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ClearTextOnFocus = cfg.ClearTextOnFocus == true,
		ZIndex = 24,
		Parent = wrap,
	})
	Pointer.Bind(box, "IBeam")
	Themes.Bind(box, {
		TextColor3 = "TextPrimary",
		PlaceholderColor3 = "TextMuted",
	})

	local clearBtn = InstanceUtil.Create("TextButton", {
		Name = "ClearInputBtn",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -3, 0.5, 0),
		Size = UDim2.new(0, 16, 0, 16),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		Visible = defaultText ~= "",
		ZIndex = 25,
		Parent = wrap,
	})
	Pointer.Bind(clearBtn, "Disappearing")
	local cIcon, cParts = Icons.Close(clearBtn, Themes.Get().TextMuted, 8, 26)
	cIcon.AnchorPoint = Vector2.new(0.5, 0.5)
	cIcon.Position = UDim2.new(0.5, 0, 0.5, 0)

	local changedSignal = Signal.new()
	local self = setmetatable({
		Flag = flag,
		Value = defaultText,
		Callback = cfg.Callback,
		Changed = changedSignal,
		Instance = wrap,
		TextBox = box,
	}, Input)

	local adjusting = false

	local function applyFilter(raw)
		local v = tostring(raw or "")
		if numericOnly then
			v = sanitizeNumeric(v)
		end
		if maxLen and #v > maxLen then
			v = string.sub(v, 1, maxLen)
		end
		return v
	end

	function self:GetValue()
		return self.Value
	end

	function self:SetValue(val, silent)
		local filtered = applyFilter(val)
		self.Value = filtered
		adjusting = true
		box.Text = filtered
		adjusting = false
		clearBtn.Visible = filtered ~= ""
		if not silent then
			changedSignal:Fire(filtered)
			if type(self.Callback) == "function" then
				task.spawn(self.Callback, filtered)
			end
		end
	end

	function self:OnChanged(fn)
		return changedSignal:Connect(fn)
	end

	local trove = section.Window.Trove
	trove:Add(changedSignal)
	trove:Add(Themes.OnChanged(function(theme)
		Icons.SetColor(cParts, theme.TextMuted)
	end))

	trove:Connect(box.Focused, function()
		Spring.Tween(stroke, { Color = Themes.Get().TextSecondary, Transparency = 0.25 }, "Fast")
	end)

	trove:Connect(box.FocusLost, function(enterPressed)
		Spring.Tween(stroke, { Color = Themes.Get().Hairline, Transparency = 0.76 }, "Fast")
		local filtered = applyFilter(box.Text)
		if filtered ~= box.Text then
			adjusting = true
			box.Text = filtered
			adjusting = false
		end
		clearBtn.Visible = filtered ~= ""
		if finishedOnly or enterPressed then
			self.Value = filtered
			changedSignal:Fire(filtered)
			if type(self.Callback) == "function" then
				task.spawn(self.Callback, filtered, enterPressed)
			end
		end
	end)

	trove:Connect(box:GetPropertyChangedSignal("Text"), function()
		if adjusting then
			return
		end
		local filtered = applyFilter(box.Text)
		if filtered ~= box.Text then
			adjusting = true
			box.Text = filtered
			adjusting = false
		end
		clearBtn.Visible = filtered ~= ""
		self.Value = filtered
		if not finishedOnly then
			changedSignal:Fire(filtered)
			if type(self.Callback) == "function" then
				task.spawn(self.Callback, filtered, false)
			end
		end
	end)

	trove:Connect(clearBtn.MouseButton1Click, function()
		self:SetValue("", false)
	end)

	if flag and section.Library and section.Library.Options then
		section.Library.Options[flag] = self
	end
	return self
end

function Input.New(section, cfg, flag)
	cfg = cfg or {}
	local title = tostring(cfg.Title or cfg.Name or "Input")
	local desc = cfg.Description and tostring(cfg.Description) or nil
	local hasDesc = desc ~= nil and desc ~= ""
	local rowH = hasDesc and 52 or 40

	local row = InstanceUtil.Create("Frame", {
		Name = "Input_" .. tostring(flag or title),
		Size = UDim2.new(1, 0, 0, rowH),
		BackgroundTransparency = 1,
		ZIndex = 22,
	})
	InstanceUtil.AddPadding(row, 8, 12, 8, 12)

	local widget = Input.CreateWidget(section, row, cfg, flag)
	local fieldWrap = widget.Instance
	fieldWrap.AnchorPoint = Vector2.new(1, 0.5)
	fieldWrap.Position = UDim2.new(1, 0, 0.5, 0)

	local cutW = -(fieldWrap.Size.X.Offset + 14)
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
		Kind = "Input",
	})
	return widget
end

return Input
