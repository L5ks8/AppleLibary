--!nocheck
-- Motion/Spring.lua: Apple-style spring & TweenService wrapper

local TweenService = game:GetService("TweenService")

local Spring = {}

Spring.Presets = {
	Snappy = TweenInfo.new(0.20, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
	Gentle = TweenInfo.new(0.32, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
	Bouncy = TweenInfo.new(0.34, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
	Fast = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
	-- Window minimize: accelerates into the restore pill (macOS "scale" effect, In-easing)
	WindowMinimize = TweenInfo.new(0.30, Enum.EasingStyle.Quart, Enum.EasingDirection.In),
	-- Window restore: decelerates out of the pill with a soft settle
	WindowRestore = TweenInfo.new(0.42, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
	PillPop = TweenInfo.new(0.26, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
}

local activeTweens = setmetatable({}, { __mode = "k" })

function Spring.Tween(instance, props, presetOrInfo)
	if typeof(instance) ~= "Instance" or not instance.Parent then
		return nil
	end
	local info = presetOrInfo
	if type(presetOrInfo) == "string" then
		info = Spring.Presets[presetOrInfo] or Spring.Presets.Snappy
	elseif typeof(presetOrInfo) ~= "TweenInfo" then
		info = Spring.Presets.Snappy
	end

	local prev = activeTweens[instance]
	if prev then
		pcall(function()
			prev:Cancel()
		end)
	end

	local ok, tween = pcall(function()
		return TweenService:Create(instance, info, props)
	end)
	if ok and tween then
		activeTweens[instance] = tween
		tween:Play()
		return tween
	end
	return nil
end

function Spring.Stop(instance)
	local prev = activeTweens[instance]
	if prev then
		pcall(function()
			prev:Cancel()
		end)
		activeTweens[instance] = nil
	end
end

function Spring.Target(instance, props, speedName)
	return Spring.Tween(instance, props, speedName or "Snappy")
end

return Spring
