--!nocheck
-- Elements/Segmented.lua: 1:1 macOS NSSegmentedControl sliding pill selector inside GroupedFormStyle row

local TextService = game:GetService("TextService")

local InstanceUtil = require("Utils/Instance")
local Pointer = require("Utils/Pointer")
local Themes = require("Themes/Themes")
local Spring = require("Motion/Spring")
local Signal = require("Core/Signal")

local Segmented = {}
Segmented.__index = Segmented

function Segmented.New(section, cfg, flag)
	cfg = cfg or {}
	local title = tostring(cfg.Title or cfg.Name or "Segment")
	local desc = cfg.Description and tostring(cfg.Description) or nil

	local values = {}
	local rawList = cfg.Values or cfg.Options or { "Off", "On" }
	for i, v in ipairs(rawList) do
		values[i] = tostring(v)
	end
	if #values == 0 then
		values = { "Off", "On" }
	end

	local count = #values
	local maxSegTextW = 0
	for _, opt in ipairs(values) do
		local b = TextService:GetTextSize(opt, 11.5, Enum.Font.GothamMedium, Vector2.new(200, 26))
		if b.X > maxSegTextW then
			maxSegTextW = b.X
		end
	end
	local segW = math.clamp(math.ceil(maxSegTextW) + 18, 42, 92)
	local trackW = (segW * count) + 4
	local stacked = trackW > 246
	local hasDesc = desc ~= nil and desc ~= ""
	local rowH = stacked and (hasDesc and 82 or 66) or (hasDesc and 52 or 40)

	local row = InstanceUtil.Create("Frame", {
		Name = "Segmented_" .. tostring(flag or title),
		Size = UDim2.new(1, 0, 0, rowH),
		BackgroundTransparency = 1,
		ZIndex = 22,
	})
	InstanceUtil.AddPadding(row, 8, 12, 8, 12)

	local textCut = stacked and 0 or -(trackW + 14)
	local titleLbl = InstanceUtil.Create("TextLabel", {
		Position = UDim2.new(0, 0, 0, (hasDesc or stacked) and 1 or 0),
		Size = UDim2.new(1, textCut, 0, (hasDesc or stacked) and 18 or (rowH - 16)),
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
			Size = UDim2.new(1, textCut, 0, 15),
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
		Name = "SegmentTrack",
		AnchorPoint = stacked and Vector2.new(0, 1) or Vector2.new(1, 0.5),
		Position = stacked and UDim2.new(0, 0, 1, 0) or UDim2.new(1, 0, 0.5, 0),
		Size = stacked and UDim2.new(1, 0, 0, 26) or UDim2.new(0, trackW, 0, 26),
		BorderSizePixel = 0,
		ZIndex = 23,
		Parent = row,
	})
	InstanceUtil.AddCorner(track, 7)
	Themes.Bind(track, {
		BackgroundColor3 = "SearchBg",
		BackgroundTransparency = "SearchTrans",
	})
	local trackStroke = InstanceUtil.AddStroke(track, Color3.new(1, 1, 1), 1, 0.72)
	Themes.Bind(trackStroke, { Color = "Hairline" })

	local thumb = InstanceUtil.Create("Frame", {
		Name = "ActiveThumb",
		Position = UDim2.new(0, 2, 0, 2),
		Size = UDim2.new(1 / count, -4, 1, -4),
		BorderSizePixel = 0,
		ZIndex = 24,
		Parent = track,
	})
	InstanceUtil.AddCorner(thumb, 5)
	Themes.Bind(thumb, { BackgroundColor3 = "ElevatedPillBg" })
	local thumbStroke = InstanceUtil.AddStroke(thumb, Color3.new(1, 1, 1), 1, 0.65)
	Themes.Bind(thumbStroke, { Color = "Hairline" })

	local initialIdx = 1
	if cfg.Default ~= nil then
		local wanted = tostring(cfg.Default)
		for i, opt in ipairs(values) do
			if opt == wanted then
				initialIdx = i
				break
			end
		end
	end

	local changedSignal = Signal.new()
	local self = setmetatable({
		Flag = flag,
		Value = values[initialIdx],
		Index = initialIdx,
		Values = values,
		Callback = cfg.Callback,
		Changed = changedSignal,
		Instance = row,
	}, Segmented)

	local buttons = {}

	local function render(animate)
		local theme = Themes.Get()
		local targetPos = UDim2.new((self.Index - 1) / count, 2, 0, 2)
		if animate then
			Spring.Tween(thumb, { Position = targetPos }, "Snappy")
		else
			thumb.Position = targetPos
		end
		thumb.BackgroundTransparency = theme.IsLight and 0.02 or 0.08
		for i, btn in ipairs(buttons) do
			btn.TextColor3 = (i == self.Index) and theme.TextPrimary or theme.TextSecondary
		end
	end

	for i, opt in ipairs(values) do
		local btn = InstanceUtil.Create("TextButton", {
			Name = "Segment_" .. opt,
			Position = UDim2.new((i - 1) / count, 0, 0, 0),
			Size = UDim2.new(1 / count, 0, 1, 0),
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			Font = Enum.Font.GothamMedium,
			Text = opt,
			TextSize = 11.5,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 25,
			Parent = track,
		})
		Pointer.Bind(btn, "PointingHand")
		buttons[i] = btn

		btn.MouseButton1Click:Connect(function()
			self:SetValue(opt, false)
		end)
	end

	function self:SetValue(val, silent)
		local wanted = tostring(val)
		local foundIdx = nil
		for i, opt in ipairs(values) do
			if opt == wanted then
				foundIdx = i
				break
			end
		end
		if not foundIdx then
			return
		end
		if self.Index == foundIdx and not silent then
			return
		end
		self.Index = foundIdx
		self.Value = values[foundIdx]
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

	render(false)
	section:AttachRow(row, {
		Title = title,
		Description = desc or "",
		Kind = "Segmented",
	})
	return self
end

return Segmented
