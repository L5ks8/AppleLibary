--!nocheck
-- Elements/Button.lua: Apple glassmorphic interactive button (Primary white pill, Accent, Secondary, Destructive)

local InstanceUtil = require("Utils/Instance")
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
	local rowH = hasDesc and 52 or 38

	local row = InstanceUtil.Create("TextButton", {
		Name = "Button_" .. title,
		Size = UDim2.new(1, 0, 0, rowH),
		AutoButtonColor = false,
		Text = "",
		LayoutOrder = section:_nextOrder(),
		ZIndex = 22,
		Parent = section.Container,
	})

	if style == "Primary" then
		InstanceUtil.AddCorner(row, 11)
		Themes.Bind(row, {
			BackgroundColor3 = "PillPrimaryBg",
		})
		row.BackgroundTransparency = 0
	elseif style == "Accent" then
		InstanceUtil.AddCorner(row, 11)
		Themes.Bind(row, { BackgroundColor3 = "Accent" })
		row.BackgroundTransparency = 0.08
	elseif style == "Destructive" then
		InstanceUtil.AddCorner(row, 11)
		Themes.Bind(row, { BackgroundColor3 = "Danger" })
		row.BackgroundTransparency = 0.14
	else
		GlassSurface.Apply(row, { Role = "Control", Radius = 11 })
	end

	InstanceUtil.AddPadding(row, 6, 14, 6, 14)

	local textColorToken = "TextPrimary"
	if style == "Primary" then
		textColorToken = "PillPrimaryText"
	elseif style == "Accent" or style == "Destructive" then
		textColorToken = "KnobColor"
	end

	local titleLbl = InstanceUtil.Create("TextLabel", {
		Position = UDim2.new(0, 0, 0, hasDesc and 2 or 0),
		Size = UDim2.new(1, -24, 0, hasDesc and 19 or (rowH - 12)),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
		Text = title,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 23,
		Parent = row,
	})
	Themes.Bind(titleLbl, { TextColor3 = textColorToken })

	if hasDesc then
		local descLbl = InstanceUtil.Create("TextLabel", {
			Position = UDim2.new(0, 0, 0, 21),
			Size = UDim2.new(1, -24, 0, 16),
			BackgroundTransparency = 1,
			Font = Enum.Font.Gotham,
			Text = desc,
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 23,
			Parent = row,
		})
		Themes.Bind(descLbl, { TextColor3 = style == "Primary" and "PillPrimaryText" or "TextMuted" })
	end

	local chevron = InstanceUtil.Create("TextLabel", {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.new(0, 18, 0, 18),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
		Text = "›",
		TextSize = 18,
		ZIndex = 23,
		Parent = row,
	})
	Themes.Bind(chevron, { TextColor3 = textColorToken })

	local trove = section.Window.Trove
	trove:Connect(row.MouseEnter, function()
		if style == "Secondary" then
			Spring.Tween(row, { BackgroundColor3 = Themes.Get().ControlHover }, "Fast")
		else
			Spring.Tween(row, { BackgroundTransparency = 0.02 }, "Fast")
		end
	end)

	trove:Connect(row.MouseLeave, function()
		local t = Themes.Get()
		if style == "Secondary" then
			Spring.Tween(row, { BackgroundColor3 = t.ControlBg }, "Fast")
		elseif style == "Primary" then
			Spring.Tween(row, { BackgroundTransparency = 0 }, "Fast")
		elseif style == "Accent" then
			Spring.Tween(row, { BackgroundTransparency = 0.08 }, "Fast")
		else
			Spring.Tween(row, { BackgroundTransparency = 0.14 }, "Fast")
		end
	end)

	trove:Connect(row.MouseButton1Click, function()
		Spring.Tween(chevron, { Position = UDim2.new(1, 3, 0.5, 0) }, "Fast")
		task.delay(0.10, function()
			if chevron.Parent then
				Spring.Tween(chevron, { Position = UDim2.new(1, 0, 0.5, 0) }, "Snappy")
			end
		end)
		if type(callback) == "function" then
			task.spawn(callback)
		end
	end)

	local obj = setmetatable({
		Instance = row,
		TitleLabel = titleLbl,
		SetTitle = function(_, newTitle)
			titleLbl.Text = tostring(newTitle)
		end,
	}, Button)

	return obj
end

return Button
