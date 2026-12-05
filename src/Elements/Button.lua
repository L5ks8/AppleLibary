--!nocheck
-- Elements/Button.lua: Pure Monochrome MacBook Glass Pill CTA buttons & settings-row pills

local InstanceUtil = require("Utils/Instance")
local Icons = require("Utils/Icons")
local Themes = require("Themes/Themes")
local GlassSurface = require("Glass/GlassSurface")
local Spring = require("Motion/Spring")

local Button = {}
Button.__index = Button

function Button.New(section, cfg)
	cfg = cfg or {}
	local title = tostring(cfg.Title or cfg.Name or "Button")
	local desc = cfg.Description and tostring(cfg.Description) or nil
	local style = cfg.Style or "Secondary" -- "Primary" | "Secondary" | "Accent" | "Destructive"
	local callback = cfg.Callback

	local hasDesc = desc ~= nil and desc ~= ""
	local isFullPill = (cfg.FullWidth == true) or (not hasDesc and style ~= "Secondary")

	if isFullPill then
		local pillBtn = InstanceUtil.Create("TextButton", {
			Name = "Button_" .. title,
			Size = UDim2.new(1, 0, 0, 40),
			AutoButtonColor = false,
			Text = "",
			LayoutOrder = section:_nextOrder(),
			ZIndex = 22,
			Parent = section.Container,
		})

		local btnScale = InstanceUtil.Create("UIScale", { Scale = 1, Parent = pillBtn })

		if style == "Primary" then
			InstanceUtil.AddCorner(pillBtn, 999)
			Themes.Bind(pillBtn, { BackgroundColor3 = "PillPrimaryBg" })
			pillBtn.BackgroundTransparency = 0
		elseif style == "Accent" then
			InstanceUtil.AddCorner(pillBtn, 999)
			Themes.Bind(pillBtn, { BackgroundColor3 = "ElevatedPillBg" })
			pillBtn.BackgroundTransparency = 0.16
			local st = InstanceUtil.AddStroke(pillBtn, Color3.new(1, 1, 1), 1, 0.72)
			Themes.Bind(st, { Color = "SpecularStroke" })
		elseif style == "Destructive" then
			InstanceUtil.AddCorner(pillBtn, 999)
			Themes.Bind(pillBtn, { BackgroundColor3 = "ControlBg" })
			pillBtn.BackgroundTransparency = 0.24
			local st = InstanceUtil.AddStroke(pillBtn, Color3.new(1, 1, 1), 1, 0.35)
			Themes.Bind(st, { Color = "Accent" })
		else
			GlassSurface.Apply(pillBtn, { Role = "Control", Radius = 999 })
		end

		local textToken = style == "Primary" and "PillPrimaryText" or "TextPrimary"

		local titleLbl = InstanceUtil.Create("TextLabel", {
			Position = UDim2.new(0, 16, 0, 0),
			Size = UDim2.new(1, -46, 1, 0),
			BackgroundTransparency = 1,
			Font = Enum.Font.GothamBold,
			Text = title,
			TextSize = 13,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 23,
			Parent = pillBtn,
		})
		Themes.Bind(titleLbl, { TextColor3 = textToken })

		local arrowIcon, arrowParts = Icons.ArrowRight(pillBtn, Themes.Get()[textToken], 12, 23)
		arrowIcon.AnchorPoint = Vector2.new(1, 0.5)
		arrowIcon.Position = UDim2.new(1, -16, 0.5, 0)

		local trove = section.Window.Trove
		trove:Add(Themes.OnChanged(function(theme)
			Icons.SetColor(arrowParts, theme[textToken])
		end))

		trove:Connect(pillBtn.MouseEnter, function()
			Spring.Tween(btnScale, { Scale = 1.01 }, "Fast")
		end)
		trove:Connect(pillBtn.MouseLeave, function()
			Spring.Tween(btnScale, { Scale = 1.0 }, "Fast")
		end)
		trove:Connect(pillBtn.MouseButton1Click, function()
			Spring.Tween(arrowIcon, { Position = UDim2.new(1, -12, 0.5, 0) }, "Fast")
			task.delay(0.10, function()
				if arrowIcon.Parent then
					Spring.Tween(arrowIcon, { Position = UDim2.new(1, -16, 0.5, 0) }, "Snappy")
				end
			end)
			if type(callback) == "function" then
				task.spawn(callback)
			end
		end)

		return setmetatable({
			Instance = pillBtn,
			TitleLabel = titleLbl,
			SetTitle = function(_, newTitle)
				titleLbl.Text = tostring(newTitle)
			end,
		}, Button)
	end

	-- Settings-row layout with fixed right capsule button (strict monochrome)
	local rowH = hasDesc and 56 or 44
	local row = InstanceUtil.Create("Frame", {
		Name = "ButtonRow_" .. title,
		Size = UDim2.new(1, 0, 0, rowH),
		ZIndex = 22,
		Parent = section.Container,
		LayoutOrder = section:_nextOrder(),
	})
	GlassSurface.Apply(row, { Role = "Control", Radius = 12 })
	InstanceUtil.AddPadding(row, 8, 12, 8, 14)

	local textLimitW = -120
	local titleLbl = InstanceUtil.Create("TextLabel", {
		Position = UDim2.new(0, 0, 0, hasDesc and 2 or 0),
		Size = UDim2.new(1, textLimitW, 0, hasDesc and 20 or (rowH - 16)),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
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
			Position = UDim2.new(0, 0, 0, 22),
			Size = UDim2.new(1, textLimitW, 0, 16),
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

	local actionText = tostring(cfg.ActionText or (style == "Destructive" and "Reset" or "Run"))
	local actionPill = InstanceUtil.Create("TextButton", {
		Name = "ActionPill",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.new(0, 102, 0, 28),
		AutoButtonColor = false,
		Font = Enum.Font.GothamBold,
		Text = actionText,
		TextSize = 12,
		BorderSizePixel = 0,
		ZIndex = 24,
		Parent = row,
	})
	InstanceUtil.AddCorner(actionPill, 999)

	local pillScale = InstanceUtil.Create("UIScale", { Scale = 1, Parent = actionPill })

	if style == "Primary" then
		Themes.Bind(actionPill, { BackgroundColor3 = "PillPrimaryBg", TextColor3 = "PillPrimaryText" })
		actionPill.BackgroundTransparency = 0
	elseif style == "Destructive" then
		Themes.Bind(actionPill, { BackgroundColor3 = "ControlBg", TextColor3 = "TextPrimary" })
		actionPill.BackgroundTransparency = 0.14
		local st = InstanceUtil.AddStroke(actionPill, Color3.new(1, 1, 1), 1, 0.35)
		Themes.Bind(st, { Color = "Accent" })
	else
		Themes.Bind(actionPill, { BackgroundColor3 = "ElevatedPillBg", TextColor3 = "TextPrimary" })
		actionPill.BackgroundTransparency = 0.14
		local st = InstanceUtil.AddStroke(actionPill, Color3.new(1, 1, 1), 1, 0.72)
		Themes.Bind(st, { Color = "SpecularStroke" })
	end

	local trove = section.Window.Trove
	trove:Connect(actionPill.MouseEnter, function()
		Spring.Tween(pillScale, { Scale = 1.04 }, "Fast")
	end)
	trove:Connect(actionPill.MouseLeave, function()
		Spring.Tween(pillScale, { Scale = 1.0 }, "Fast")
	end)
	trove:Connect(actionPill.MouseButton1Click, function()
		Spring.Tween(pillScale, { Scale = 0.96 }, "Fast")
		task.delay(0.08, function()
			if actionPill.Parent then
				Spring.Tween(pillScale, { Scale = 1.0 }, "Snappy")
			end
		end)
		if type(callback) == "function" then
			task.spawn(callback)
		end
	end)

	return setmetatable({
		Instance = row,
		ActionButton = actionPill,
		TitleLabel = titleLbl,
		SetTitle = function(_, newTitle)
			titleLbl.Text = tostring(newTitle)
		end,
	}, Button)
end

return Button
