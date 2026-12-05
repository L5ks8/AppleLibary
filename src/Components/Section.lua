--!nocheck
-- Components/Section.lua: Deterministic zero-overlap glass card container

local InstanceUtil = require("Utils/Instance")
local Themes = require("Themes/Themes")
local GlassSurface = require("Glass/GlassSurface")

local ButtonElement = require("Elements/Button")
local ToggleElement = require("Elements/Toggle")
local CheckboxElement = require("Elements/Checkbox")
local SliderElement = require("Elements/Slider")
local DropdownElement = require("Elements/Dropdown")
local ParagraphElement = require("Elements/Paragraph")

local Section = {}
Section.__index = Section

local PAD_TOP = 14
local PAD_BOTTOM = 14
local PAD_LR = 14

function Section.New(tabObj, cfg)
	cfg = cfg or {}
	local title = tostring(cfg.Title or cfg.Name or "Section")
	local order = tabObj:_nextOrder()

	-- AutomaticSize = None + explicit UIListLayout.AbsoluteContentSize calculation prevents nested ScrollingFrame overlap bugs
	local card = InstanceUtil.Create("Frame", {
		Name = "Section_" .. title,
		Size = UDim2.new(1, 0, 0, 62),
		AutomaticSize = Enum.AutomaticSize.None,
		LayoutOrder = order,
		ZIndex = 20,
		Parent = tabObj.Page,
	})
	GlassSurface.Apply(card, { Role = "Card", Radius = 14 })
	InstanceUtil.AddPadding(card, PAD_TOP, PAD_LR, PAD_BOTTOM, PAD_LR)

	local list = InstanceUtil.AddListLayout(card, 8, Enum.FillDirection.Vertical, Enum.SortOrder.LayoutOrder)
	list.HorizontalAlignment = Enum.HorizontalAlignment.Left

	local header = InstanceUtil.Create("Frame", {
		Name = "SectionHeader",
		Size = UDim2.new(1, 0, 0, 20),
		BackgroundTransparency = 1,
		LayoutOrder = 1,
		ZIndex = 21,
		Parent = card,
	})

	local accentDot = InstanceUtil.Create("Frame", {
		Size = UDim2.new(0, 7, 0, 7),
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 0, 0.5, 0),
		BorderSizePixel = 0,
		ZIndex = 22,
		Parent = header,
	})
	InstanceUtil.AddCorner(accentDot, 4)
	Themes.Bind(accentDot, { BackgroundColor3 = cfg.AccentToken or "Accent" })

	local titleLbl = InstanceUtil.Create("TextLabel", {
		Position = UDim2.new(0, 14, 0, 0),
		Size = UDim2.new(1, -14, 1, 0),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
		Text = title,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 22,
		Parent = header,
	})
	Themes.Bind(titleLbl, { TextColor3 = "TextSecondary" })

	local divider = InstanceUtil.Create("Frame", {
		Name = "Divider",
		Size = UDim2.new(1, 0, 0, 1),
		BorderSizePixel = 0,
		LayoutOrder = 2,
		ZIndex = 21,
		Parent = card,
	})
	Themes.Bind(divider, { BackgroundColor3 = "Hairline" })

	local function updateSectionHeight()
		if not card.Parent then
			return
		end
		local contentH = list.AbsoluteContentSize.Y
		card.Size = UDim2.new(1, 0, 0, contentH + PAD_TOP + PAD_BOTTOM)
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
		Container = card,
		ListLayout = list,
		_order = 2,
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
	local ctrl = ButtonElement.New(self, cfg)
	self:UpdateLayout()
	task.defer(function()
		self:UpdateLayout()
	end)
	return ctrl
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
	local ctrl = ParagraphElement.New(self, cfg)
	self:UpdateLayout()
	task.defer(function()
		self:UpdateLayout()
	end)
	return ctrl
end

return Section
