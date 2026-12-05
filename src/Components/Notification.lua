--!nocheck
-- Components/Notification.lua: Apple glassmorphic floating toast notifications

local InstanceUtil = require("Utils/Instance")
local Themes = require("Themes/Themes")
local GlassSurface = require("Glass/GlassSurface")
local Spring = require("Motion/Spring")

local Notification = {}

local container = nil
local rootTrove = nil

function Notification.Init(overlayLayer, trove)
	rootTrove = trove
	if container and container.Parent then
		container:Destroy()
	end

	container = InstanceUtil.Create("Frame", {
		Name = "NotificationStack",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -20, 1, -20),
		Size = UDim2.new(0, 320, 0, 400),
		BackgroundTransparency = 1,
		ZIndex = 700,
		Parent = overlayLayer,
	})

	local layout = InstanceUtil.AddListLayout(
		container,
		10,
		Enum.FillDirection.Vertical,
		Enum.SortOrder.LayoutOrder,
		Enum.HorizontalAlignment.Right,
		Enum.VerticalAlignment.Bottom
	)
	layout.VerticalAlignment = Enum.VerticalAlignment.Bottom

	if rootTrove then
		rootTrove:Add(container)
	end
end

function Notification.Notify(cfg)
	if not container or not container.Parent then
		return nil
	end

	cfg = cfg or {}
	local title = tostring(cfg.Title or "Notification")
	local desc = tostring(cfg.Content or cfg.Description or "")
	local duration = tonumber(cfg.Duration) or 4
	local kind = cfg.Type or "Info" -- "Info" | "Success" | "Warning" | "Danger"

	local accentToken = "Accent"
	if kind == "Success" then
		accentToken = "Success"
	elseif kind == "Warning" then
		accentToken = "Warning"
	elseif kind == "Danger" or kind == "Error" then
		accentToken = "Danger"
	end

	local toastWrapper = InstanceUtil.Create("Frame", {
		Name = "ToastWrapper",
		Size = UDim2.new(1, 0, 0, 74),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		ZIndex = 701,
		Parent = container,
	})

	local card = InstanceUtil.Create("Frame", {
		Name = "ToastCard",
		Position = UDim2.new(1, 30, 0, 0),
		Size = UDim2.new(1, 0, 1, 0),
		ZIndex = 702,
		Parent = toastWrapper,
	})
	GlassSurface.Apply(card, { Role = "Popover", Radius = 14 })
	InstanceUtil.AddPadding(card, 10, 14, 12, 14)

	local accentPill = InstanceUtil.Create("Frame", {
		Size = UDim2.new(0, 4, 1, -4),
		Position = UDim2.new(0, -2, 0, 2),
		BorderSizePixel = 0,
		ZIndex = 703,
		Parent = card,
	})
	InstanceUtil.AddCorner(accentPill, 2)
	Themes.Bind(accentPill, { BackgroundColor3 = accentToken })

	local titleLbl = InstanceUtil.Create("TextLabel", {
		Position = UDim2.new(0, 10, 0, 0),
		Size = UDim2.new(1, -14, 0, 20),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
		Text = title,
		TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 703,
		Parent = card,
	})
	Themes.Bind(titleLbl, { TextColor3 = "TextPrimary" })

	local descLbl = InstanceUtil.Create("TextLabel", {
		Position = UDim2.new(0, 10, 0, 20),
		Size = UDim2.new(1, -14, 0, 32),
		BackgroundTransparency = 1,
		Font = Enum.Font.Gotham,
		Text = desc,
		TextSize = 12,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		ZIndex = 703,
		Parent = card,
	})
	Themes.Bind(descLbl, { TextColor3 = "TextSecondary" })

	local progressTrack = InstanceUtil.Create("Frame", {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 10, 1, 6),
		Size = UDim2.new(1, -10, 0, 3),
		BorderSizePixel = 0,
		ZIndex = 703,
		Parent = card,
	})
	InstanceUtil.AddCorner(progressTrack, 2)
	Themes.Bind(progressTrack, { BackgroundColor3 = "Hairline" })

	local progressFill = InstanceUtil.Create("Frame", {
		Size = UDim2.new(1, 0, 1, 0),
		BorderSizePixel = 0,
		ZIndex = 704,
		Parent = progressTrack,
	})
	InstanceUtil.AddCorner(progressFill, 2)
	Themes.Bind(progressFill, { BackgroundColor3 = accentToken })

	Spring.Tween(card, { Position = UDim2.new(0, 0, 0, 0) }, "Bouncy")
	Spring.Tween(progressFill, { Size = UDim2.new(0, 0, 1, 0) }, TweenInfo.new(duration, Enum.EasingStyle.Linear))

	local dismissed = false
	local function dismiss()
		if dismissed then
			return
		end
		dismissed = true
		if card.Parent then
			Spring.Tween(card, { Position = UDim2.new(1, 30, 0, 0) }, "Snappy")
		end
		task.delay(0.24, function()
			if toastWrapper.Parent then
				toastWrapper:Destroy()
			end
		end)
	end

	task.delay(duration, dismiss)

	return {
		Dismiss = dismiss,
	}
end

return Notification
