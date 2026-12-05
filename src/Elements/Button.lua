--!nocheck
-- Elements/Button.lua: 1:1 macOS System Settings flat grouped row with native 24px Push Button

local TextService = game:GetService("TextService")

local InstanceUtil = require("Utils/Instance")
local Themes = require("Themes/Themes")
local Spring = require("Motion/Spring")

local Button = {}
Button.__index = Button

function Button.New(section, cfg)
	cfg = cfg or {}
	local title = tostring(cfg.Title or cfg.Name or "Button")
	local desc = cfg.Description and tostring(cfg.Description) or nil
	local style = cfg.Style or "Secondary" -- "Primary" | "Secondary" | "Accent" | "Destructive"
	local actionText = tostring(cfg.ActionText or (style == "Destructive" and "Reset..." or "Run"))
	local callback = cfg.Callback

	local hasDesc = desc ~= nil and desc ~= ""
	local rowH = hasDesc and 52 or 40

	local labelBounds = TextService:GetTextSize(actionText, 12, Enum.Font.GothamMedium, Vector2.new(300, 24))
	local btnW = math.clamp(math.ceil(labelBounds.X) + 22, 66, 136)

	local row = InstanceUtil.Create("Frame", {
		Name = "ButtonRow_" .. title,
		Size = UDim2.new(1, 0, 0, rowH),
		BackgroundTransparency = 1,
		ZIndex = 22,
	})
	InstanceUtil.AddPadding(row, 8, 12, 8, 12)

	local textLimitW = -(btnW + 14)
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

	if hasDesc then
		local descLbl = InstanceUtil.Create("TextLabel", {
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

	-- Native macOS 24px Push Button (Radius = 6)
	local pushBtn = InstanceUtil.Create("TextButton", {
		Name = "PushButton",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.new(0, btnW, 0, 24),
		AutoButtonColor = false,
		Font = Enum.Font.GothamMedium,
		Text = actionText,
		TextSize = 12,
		BorderSizePixel = 0,
		ZIndex = 24,
		Parent = row,
	})
	InstanceUtil.AddCorner(pushBtn, 6)

	if style == "Primary" then
		Themes.Bind(pushBtn, { BackgroundColor3 = "PillPrimaryBg", TextColor3 = "PillPrimaryText" })
		pushBtn.BackgroundTransparency = 0
	elseif style == "Destructive" then
		Themes.Bind(pushBtn, { BackgroundColor3 = "ControlBg", TextColor3 = "TextPrimary" })
		pushBtn.BackgroundTransparency = 0.08
		local st = InstanceUtil.AddStroke(pushBtn, Color3.new(1, 1, 1), 1, 0.45)
		Themes.Bind(st, { Color = "Accent" })
	else
		Themes.Bind(pushBtn, {
			BackgroundColor3 = "ControlBg",
			BackgroundTransparency = "ControlTransparency",
			TextColor3 = "TextPrimary",
		})
		local st = InstanceUtil.AddStroke(pushBtn, Color3.new(1, 1, 1), 1, 0.72)
		Themes.Bind(st, { Color = "Hairline" })
	end

	local trove = section.Window.Trove
	trove:Connect(pushBtn.MouseEnter, function()
		if style ~= "Primary" then
			Spring.Tween(pushBtn, { BackgroundColor3 = Themes.Get().ControlHover }, "Fast")
		end
	end)
	trove:Connect(pushBtn.MouseLeave, function()
		if style ~= "Primary" then
			Spring.Tween(pushBtn, { BackgroundColor3 = Themes.Get().ControlBg }, "Fast")
		end
	end)
	trove:Connect(pushBtn.MouseButton1Click, function()
		local prevTrans = pushBtn.BackgroundTransparency
		Spring.Tween(pushBtn, { BackgroundTransparency = math.min(0.4, prevTrans + 0.14) }, "Fast")
		task.delay(0.09, function()
			if pushBtn.Parent then
				local target = style == "Primary" and 0 or (style == "Destructive" and 0.08 or Themes.Get().ControlTransparency)
				Spring.Tween(pushBtn, { BackgroundTransparency = target }, "Fast")
			end
		end)
		if type(callback) == "function" then
			task.spawn(callback)
		end
	end)

	section:AttachRow(row, {
		Title = title,
		Description = desc or "",
		Kind = "Button",
	})

	return setmetatable({
		Instance = row,
		ActionButton = pushBtn,
		TitleLabel = titleLbl,
		SetTitle = function(_, newTitle)
			titleLbl.Text = tostring(newTitle)
		end,
	}, Button)
end

return Button
