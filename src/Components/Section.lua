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

return Section
