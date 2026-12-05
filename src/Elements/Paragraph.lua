--!nocheck
-- Elements/Paragraph.lua: Apple glass status/information block inside a Section

local InstanceUtil = require("Utils/Instance")
local Themes = require("Themes/Themes")
local GlassSurface = require("Glass/GlassSurface")

local Paragraph = {}
Paragraph.__index = Paragraph

function Paragraph.New(section, cfg)
	cfg = cfg or {}
	local title = tostring(cfg.Title or "Status")
	local content = tostring(cfg.Content or cfg.Desc or "")

	local card = InstanceUtil.Create("Frame", {
		Name = "Paragraph_" .. title,
		Size = UDim2.new(1, 0, 0, 52),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = section:_nextOrder(),
		ZIndex = 22,
		Parent = section.Container,
	})
	GlassSurface.Apply(card, { Role = "Control", Radius = 11 })
	InstanceUtil.AddPadding(card, 10, 12, 10, 14)
	InstanceUtil.AddListLayout(card, 4, Enum.FillDirection.Vertical, Enum.SortOrder.LayoutOrder)

	local titleLbl = InstanceUtil.Create("TextLabel", {
		Size = UDim2.new(1, 0, 0, 16),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
		Text = title,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		LayoutOrder = 1,
		ZIndex = 23,
		Parent = card,
	})
	Themes.Bind(titleLbl, { TextColor3 = "TextPrimary" })

	local bodyLbl = InstanceUtil.Create("TextLabel", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Font = Enum.Font.Gotham,
		Text = content,
		TextSize = 12,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		LayoutOrder = 2,
		ZIndex = 23,
		Parent = card,
	})
	Themes.Bind(bodyLbl, { TextColor3 = "TextSecondary" })

	local self = setmetatable({
		Instance = card,
		TitleLabel = titleLbl,
		BodyLabel = bodyLbl,
	}, Paragraph)

	function self:SetTitle(newTitle)
		titleLbl.Text = tostring(newTitle)
	end

	function self:SetContent(newContent)
		bodyLbl.Text = tostring(newContent)
	end

	function self:SetDesc(newContent)
		bodyLbl.Text = tostring(newContent)
	end

	return self
end

return Paragraph
