--!nocheck
-- Elements/Paragraph.lua: 1:1 macOS GroupedFormStyle flat info row with explicit TextService height

local TextService = game:GetService("TextService")

local InstanceUtil = require("Utils/Instance")
local Themes = require("Themes/Themes")

local Paragraph = {}
Paragraph.__index = Paragraph

function Paragraph.New(section, cfg)
	cfg = cfg or {}
	local title = tostring(cfg.Title or "Info")
	local content = tostring(cfg.Content or cfg.Desc or "")

	local card = InstanceUtil.Create("Frame", {
		Name = "Paragraph_" .. title,
		Size = UDim2.new(1, 0, 0, 52),
		BackgroundTransparency = 1,
		AutomaticSize = Enum.AutomaticSize.None,
		ZIndex = 22,
	})
	InstanceUtil.AddPadding(card, 10, 12, 10, 12)

	local titleLbl = InstanceUtil.Create("TextLabel", {
		Position = UDim2.new(0, 0, 0, 0),
		Size = UDim2.new(1, 0, 0, 18),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamMedium,
		Text = title,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 23,
		Parent = card,
	})
	Themes.Bind(titleLbl, { TextColor3 = "TextPrimary" })

	local bodyLbl = InstanceUtil.Create("TextLabel", {
		Position = UDim2.new(0, 0, 0, 20),
		Size = UDim2.new(1, 0, 0, 16),
		BackgroundTransparency = 1,
		Font = Enum.Font.Gotham,
		Text = content,
		TextSize = 11,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		ZIndex = 23,
		Parent = card,
	})
	Themes.Bind(bodyLbl, { TextColor3 = "TextMuted" })

	local function recomputeHeight()
		local availW = math.max(180, (card.AbsoluteSize.X > 0 and card.AbsoluteSize.X - 24) or 440)
		local bounds = TextService:GetTextSize(bodyLbl.Text, 11, Enum.Font.Gotham, Vector2.new(availW, 2000))
		local bodyH = math.max(14, math.ceil(bounds.Y) + 2)
		bodyLbl.Size = UDim2.new(1, 0, 0, bodyH)
		card.Size = UDim2.new(1, 0, 0, 20 + bodyH + 20)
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

	section:AttachRow(card, {
		Title = title,
		Description = content or "",
		Kind = "Paragraph",
	})
	recomputeHeight()
	task.defer(recomputeHeight)

	return self
end

return Paragraph
