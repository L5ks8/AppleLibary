--!nocheck
-- Elements/Paragraph.lua: Explicit TextService-measured glass info block (zero AutomaticSize overlap bugs)

local TextService = game:GetService("TextService")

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
		Size = UDim2.new(1, 0, 0, 56),
		AutomaticSize = Enum.AutomaticSize.None,
		LayoutOrder = section:_nextOrder(),
		ZIndex = 22,
		Parent = section.Container,
	})
	GlassSurface.Apply(card, { Role = "Control", Radius = 12 })
	InstanceUtil.AddPadding(card, 10, 14, 12, 14)

	local titleLbl = InstanceUtil.Create("TextLabel", {
		Position = UDim2.new(0, 0, 0, 0),
		Size = UDim2.new(1, 0, 0, 18),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
		Text = title,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 23,
		Parent = card,
	})
	Themes.Bind(titleLbl, { TextColor3 = "TextPrimary" })

	local bodyLbl = InstanceUtil.Create("TextLabel", {
		Position = UDim2.new(0, 0, 0, 21),
		Size = UDim2.new(1, 0, 0, 18),
		BackgroundTransparency = 1,
		Font = Enum.Font.Gotham,
		Text = content,
		TextSize = 12,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		ZIndex = 23,
		Parent = card,
	})
	Themes.Bind(bodyLbl, { TextColor3 = "TextSecondary" })

	local function recomputeHeight()
		local availW = math.max(180, (card.AbsoluteSize.X > 0 and card.AbsoluteSize.X - 28) or 500)
		local bounds = TextService:GetTextSize(bodyLbl.Text, 12, Enum.Font.Gotham, Vector2.new(availW, 2000))
		local bodyH = math.max(16, math.ceil(bounds.Y) + 2)
		bodyLbl.Size = UDim2.new(1, 0, 0, bodyH)
		card.Size = UDim2.new(1, 0, 0, 21 + bodyH + 22)
		if section and section.UpdateLayout then
			section:UpdateLayout()
		end
	end

	local trove = section.Window.Trove
	trove:Connect(card:GetPropertyChangedSignal("AbsoluteSize"), recomputeHeight)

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
		recomputeHeight()
	end

	function self:SetDesc(newContent)
		self:SetContent(newContent)
	end

	recomputeHeight()
	task.defer(recomputeHeight)

	return self
end

return Paragraph
