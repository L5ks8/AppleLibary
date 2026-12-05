--!nocheck
-- Components/Section.lua: 1:1 macOS GroupedFormStyle box (outer header above 10px card, flat rows + 12px inset dividers)

local InstanceUtil = require("Utils/Instance")
local Themes = require("Themes/Themes")

local KeybindElement = require("Elements/Keybind")
local InputElement = require("Elements/Input")
local SegmentedElement = require("Elements/Segmented")
local ColorPickerElement = require("Elements/ColorPicker")
local ButtonElement = require("Elements/Button")
local ToggleElement = require("Elements/Toggle")
local CheckboxElement = require("Elements/Checkbox")
local SliderElement = require("Elements/Slider")
local DropdownElement = require("Elements/Dropdown")
local ParagraphElement = require("Elements/Paragraph")
local AccentPickerElement = require("Elements/AccentPicker")
local StepperElement = require("Elements/Stepper")
local PickerElement = require("Elements/Picker")

local Section = {}
Section.__index = Section

function Section.New(tabObj, cfg)
	cfg = cfg or {}
	local rawTitle = cfg.Title or cfg.Name
	local hasTitle = rawTitle ~= nil and tostring(rawTitle) ~= ""
	local title = hasTitle and tostring(rawTitle) or ""
	local order = tabObj:_nextOrder()

	local wrapper = InstanceUtil.Create("Frame", {
		Name = "Section_" .. (hasTitle and title or tostring(order)),
		Size = UDim2.new(1, 0, 0, 60),
		BackgroundTransparency = 1,
		AutomaticSize = Enum.AutomaticSize.None,
		LayoutOrder = order,
		ZIndex = 19,
		Parent = tabObj.Page,
	})

	local cardTopOffset = 0
	if hasTitle then
		cardTopOffset = 22
		local headerLbl = InstanceUtil.Create("TextLabel", {
			Name = "ExternalHeader",
			Position = UDim2.new(0, 6, 0, 0),
			Size = UDim2.new(1, -12, 0, 18),
			BackgroundTransparency = 1,
			Font = Enum.Font.GothamBold,
			Text = title,
			TextSize = 13,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 20,
			Parent = wrapper,
		})
		Themes.Bind(headerLbl, { TextColor3 = "TextPrimary" })
	end

	-- Single outer 10px macOS GroupedFormStyle container holding FLAT rows
	local card = InstanceUtil.Create("Frame", {
		Name = "GroupedCard",
		Position = UDim2.new(0, 0, 0, cardTopOffset),
		Size = UDim2.new(1, 0, 0, 40),
		AutomaticSize = Enum.AutomaticSize.None,
		ClipsDescendants = true,
		ZIndex = 20,
		Parent = wrapper,
	})
	InstanceUtil.AddCorner(card, 10)
	Themes.Bind(card, {
		BackgroundColor3 = "CardBg",
		BackgroundTransparency = "CardTransparency",
	})
	local cardStroke = InstanceUtil.AddStroke(card, Color3.new(1, 1, 1), 1, 0.72)
	Themes.Bind(cardStroke, { Color = "Hairline" })

	local list = InstanceUtil.AddListLayout(card, 0, Enum.FillDirection.Vertical, Enum.SortOrder.LayoutOrder)
	list.HorizontalAlignment = Enum.HorizontalAlignment.Left

	local function updateSectionHeight()
		if not wrapper.Parent then
			return
		end
		local contentH = list.AbsoluteContentSize.Y
		card.Size = UDim2.new(1, 0, 0, contentH)
		wrapper.Size = UDim2.new(1, 0, 0, cardTopOffset + contentH)
		if tabObj and tabObj._syncCanvas then
			tabObj:_syncCanvas()
		end
	end

	local trove = tabObj.Window.Trove
	trove:Connect(list:GetPropertyChangedSignal("AbsoluteContentSize"), updateSectionHeight)

	local self = setmetatable({
		Tab = tabObj,
		Window = tabObj.Window,
		Library = tabObj.Window.Library,
		Title = title,
		Wrapper = wrapper,
		Container = card,
		ListLayout = list,
		_order = 0,
		_rowCount = 0,
		_updateHeight = updateSectionHeight,
	}, Section)

	updateSectionHeight()
	task.defer(updateSectionHeight)

	return self
end

function Section:UpdateLayout()
	if self._updateHeight then
		self._updateHeight()
	end
end

function Section:_nextOrder()
	self._order += 1
	return self._order
end

-- Automatically inserts a 12px-inset 1px hairline divider before every flat row after row 1
function Section:AttachRow(rowFrame, meta)
	if self._rowCount > 0 then
		local divHolder = InstanceUtil.Create("Frame", {
			Name = "RowDividerHolder",
			Size = UDim2.new(1, 0, 0, 1),
			BackgroundTransparency = 1,
			LayoutOrder = self:_nextOrder(),
			ZIndex = 21,
			Parent = self.Container,
		})
		local line = InstanceUtil.Create("Frame", {
			Name = "Hairline",
			Position = UDim2.new(0, 12, 0, 0),
			Size = UDim2.new(1, -24, 0, 1),
			BorderSizePixel = 0,
			ZIndex = 21,
			Parent = divHolder,
		})
		Themes.Bind(line, {
			BackgroundColor3 = "RowDivider",
			BackgroundTransparency = "RowDividerTrans",
		})
	end

	self._lastAttachedRow = rowFrame
	self._lastAttachedMeta = meta
	self._rowCount += 1
	rowFrame.LayoutOrder = self:_nextOrder()
	rowFrame.Parent = self.Container
	if type(meta) == "table" and meta.Title and self.Window and self.Window.RegisterSearchItem then
		self.Window:RegisterSearchItem({
			Title = tostring(meta.Title),
			Description = meta.Description and tostring(meta.Description) or "",
			Kind = meta.Kind or "Setting",
			Tab = self.Tab,
			Section = self,
			Row = rowFrame,
		})
	end
	self:UpdateLayout()
	task.defer(function()
		self:UpdateLayout()
	end)
end

function Section:_registerOption(flag, control)
	if flag and self.Library and self.Library.Options then
		self.Library.Options[flag] = control
	end
	if flag and self.Window and self.Window.RegisterOptionTarget and control then
		local attachedMeta = self._lastAttachedMeta
		local resolvedRow = control.Instance or self._lastAttachedRow
		local resolvedTitle = control.Title or (attachedMeta and attachedMeta.Title) or tostring(flag)
		self.Window:RegisterOptionTarget(flag, {
			Flag = flag,
			Title = resolvedTitle,
			Tab = self.Tab,
			Section = self,
			Row = resolvedRow,
			Control = control,
		})
	end
	self:UpdateLayout()
	task.defer(function()
		self:UpdateLayout()
	end)
	return control
end

function Section:AddButton(cfg)
	return ButtonElement.New(self, cfg)
end

function Section:AddToggle(flag, cfg)
	if type(flag) == "table" then
		cfg = flag
		flag = cfg.Flag or cfg.Title
	end
	local ctrl = ToggleElement.New(self, cfg, flag)
	return self:_registerOption(flag, ctrl)
end

function Section:AddCheckbox(flag, cfg)
	if type(flag) == "table" then
		cfg = flag
		flag = cfg.Flag or cfg.Title
	end
	local ctrl = CheckboxElement.New(self, cfg, flag)
	return self:_registerOption(flag, ctrl)
end

function Section:AddSlider(flag, cfg)
	if type(flag) == "table" then
		cfg = flag
		flag = cfg.Flag or cfg.Title
	end
	local ctrl = SliderElement.New(self, cfg, flag)
	return self:_registerOption(flag, ctrl)
end

function Section:AddDropdown(flag, cfg)
	if type(flag) == "table" then
		cfg = flag
		flag = cfg.Flag or cfg.Title
	end
	local ctrl = DropdownElement.New(self, cfg, flag)
	return self:_registerOption(flag, ctrl)
end

function Section:AddSmallDropdown(flag, cfg)
	if type(flag) == "table" then
		cfg = flag
		flag = cfg.Flag or cfg.Title
	end
	cfg = table.clone(cfg or {})
	cfg.Size = "Small"
	return self:AddDropdown(flag, cfg)
end

function Section:AddBigDropdown(flag, cfg)
	if type(flag) == "table" then
		cfg = flag
		flag = cfg.Flag or cfg.Title
	end
	cfg = table.clone(cfg or {})
	cfg.Size = "Big"
	return self:AddDropdown(flag, cfg)
end

function Section:AddMultiDropdown(flag, cfg)
	if type(flag) == "table" then
		cfg = flag
		flag = cfg.Flag or cfg.Title
	end
	cfg = table.clone(cfg or {})
	cfg.Multi = true
	if not cfg.Size then
		cfg.Size = "Big"
	end
	return self:AddDropdown(flag, cfg)
end

function Section:AddParagraph(cfg)
	return ParagraphElement.New(self, cfg)
end

function Section:AddAccentPicker(flag, cfg)
	if type(flag) == "table" then
		cfg = flag
		flag = cfg.Flag or cfg.Title
	end
	local ctrl = AccentPickerElement.New(self, cfg, flag)
	return self:_registerOption(flag, ctrl)
end

function Section:AddKeybind(flag, cfg)
	if type(flag) == "table" then
		cfg = flag
		flag = cfg.Flag or cfg.Title
	end
	local ctrl = KeybindElement.New(self, cfg, flag)
	return self:_registerOption(flag, ctrl)
end

function Section:AddInput(flag, cfg)
	if type(flag) == "table" then
		cfg = flag
		flag = cfg.Flag or cfg.Title
	end
	local ctrl = InputElement.New(self, cfg, flag)
	return self:_registerOption(flag, ctrl)
end

function Section:AddSegmented(flag, cfg)
	if type(flag) == "table" then
		cfg = flag
		flag = cfg.Flag or cfg.Title
	end
	local ctrl = SegmentedElement.New(self, cfg, flag)
	return self:_registerOption(flag, ctrl)
end

function Section:AddColorPicker(flag, cfg)
	if type(flag) == "table" then
		cfg = flag
		flag = cfg.Flag or cfg.Title
	end
	local ctrl = ColorPickerElement.New(self, cfg, flag)
	return self:_registerOption(flag, ctrl)
end

function Section:AddStepper(flag, cfg)
	if type(flag) == "table" then
		cfg = flag
		flag = cfg.Flag or cfg.Title
	end
	local ctrl = StepperElement.New(self, cfg, flag)
	return self:_registerOption(flag, ctrl)
end

function Section:AddPicker(flag, cfg)
	if type(flag) == "table" then
		cfg = flag
		flag = cfg.Flag or cfg.Title
	end
	local ctrl = PickerElement.New(self, cfg, flag)
	return self:_registerOption(flag, ctrl)
end

function Section:AddDatePicker(flag, cfg)
	if type(flag) == "table" then
		cfg = flag
		flag = cfg.Flag or cfg.Title
	end
	cfg = table.clone(cfg or {})
	cfg.Mode = cfg.Mode or "Date"
	return self:AddPicker(flag, cfg)
end

function Section:AddTimePicker(flag, cfg)
	if type(flag) == "table" then
		cfg = flag
		flag = cfg.Flag or cfg.Title
	end
	cfg = table.clone(cfg or {})
	cfg.Mode = cfg.Mode or "Time"
	cfg.Style = cfg.Style or "Wheels"
	return self:AddPicker(flag, cfg)
end

function Section:AddWheelPicker(flag, cfg)
	if type(flag) == "table" then
		cfg = flag
		flag = cfg.Flag or cfg.Title
	end
	cfg = table.clone(cfg or {})
	cfg.Style = "Wheels"
	return self:AddPicker(flag, cfg)
end

-- Side-by-side multi-column row (e.g. Left = Date Picker, Right = Time Wheel / Toggle / Slider)
function Section:AddSplit(countOrCfg)
	local colCount = 2
	local weights = nil
	if type(countOrCfg) == "number" then
		colCount = math.clamp(math.floor(countOrCfg), 2, 4)
	elseif type(countOrCfg) == "table" then
		colCount = math.clamp(math.floor(tonumber(countOrCfg.Columns or countOrCfg.Count) or 2), 2, 4)
		weights = type(countOrCfg.Weights) == "table" and countOrCfg.Weights or nil
	end

	local normWeights = {}
	local totalW = 0
	for i = 1, colCount do
		local w = (weights and tonumber(weights[i]) and tonumber(weights[i]) > 0) and tonumber(weights[i]) or 1
		normWeights[i] = w
		totalW += w
	end

	local splitRow = InstanceUtil.Create("Frame", {
		Name = "SplitRow_" .. tostring(self._order + 1),
		Size = UDim2.new(1, 0, 0, 40),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		ZIndex = 21,
	})

	local colSections = {}
	local colLists = {}
	local colFrames = {}

	local function syncSplitHeight()
		if not splitRow.Parent then return end
		local maxH = 0
		for i = 1, colCount do
			local h = colLists[i] and colLists[i].AbsoluteContentSize.Y or 0
			if h > maxH then
				maxH = h
			end
		end
		maxH = math.max(maxH, 38)
		splitRow.Size = UDim2.new(1, 0, 0, maxH)
		for i = 1, colCount do
			local f = colFrames[i]
			f.Size = UDim2.new(f.Size.X.Scale, f.Size.X.Offset, 0, maxH)
		end
		self:UpdateLayout()
	end

	local trove = self.Window.Trove
	local xAcc = 0
	for i = 1, colCount do
		local wScale = normWeights[i] / totalW
		local hasLeftDiv = i > 1
		local hasRightDiv = i < colCount
		local xOff = hasLeftDiv and 1 or 0
		local wCut = (hasLeftDiv and 1 or 0) + (hasRightDiv and 0 or 0)

		if hasLeftDiv then
			local vDiv = InstanceUtil.Create("Frame", {
				Name = "ColumnDivider_" .. i,
				Position = UDim2.new(xAcc, 0, 0, 0),
				Size = UDim2.new(0, 1, 1, 0),
				BorderSizePixel = 0,
				ZIndex = 22,
				Parent = splitRow,
			})
			Themes.Bind(vDiv, {
				BackgroundColor3 = "RowDivider",
				BackgroundTransparency = "RowDividerTrans",
			})
		end

		local colFrame = InstanceUtil.Create("Frame", {
			Name = "SplitCol_" .. i,
			Position = UDim2.new(xAcc, xOff, 0, 0),
			Size = UDim2.new(wScale, -wCut, 0, 40),
			BackgroundTransparency = 1,
			ClipsDescendants = true,
			ZIndex = 21,
			Parent = splitRow,
		})
		local colList = InstanceUtil.AddListLayout(colFrame, 0, Enum.FillDirection.Vertical, Enum.SortOrder.LayoutOrder)
		colList.HorizontalAlignment = Enum.HorizontalAlignment.Left

		local colSub = setmetatable({
			Tab = self.Tab,
			Window = self.Window,
			Library = self.Library,
			Title = self.Title,
			Wrapper = splitRow,
			Container = colFrame,
			ListLayout = colList,
			_order = 0,
			_rowCount = 0,
			_updateHeight = syncSplitHeight,
		}, Section)

		colFrames[i] = colFrame
		colLists[i] = colList
		colSections[i] = colSub
		trove:Connect(colList:GetPropertyChangedSignal("AbsoluteContentSize"), syncSplitHeight)

		xAcc += wScale
	end

	self:AttachRow(splitRow)
	syncSplitHeight()
	task.defer(syncSplitHeight)

	local splitObj = {
		Instance = splitRow,
		Columns = colSections,
		Left = colSections[1],
		Right = colSections[2],
		Center = colCount == 3 and colSections[2] or nil,
		UpdateLayout = syncSplitHeight,
	}
	function splitObj:GetColumn(idx)
		return colSections[idx]
	end
	return splitObj
end

Section.AddColumns = Section.AddSplit
Section.AddRow = Section.AddSplit

return Section
