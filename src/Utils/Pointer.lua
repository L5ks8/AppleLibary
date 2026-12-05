--!nocheck
-- Utils/Pointer.lua: 1:1 Apple macOS Pointing Devices HIG Cursor System

local ContentProvider = game:GetService("ContentProvider")
local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local InstanceUtil = require("Utils/Instance")

local Pointer = {}

Pointer.Enabled = true

Pointer.CURSORS = {
	Default = {
		Image = "rbxassetid://124923672016287",
		Fallback = "rbxthumb://type=Asset&id=108053159016222&w=150&h=150",
		LightImage = "rbxassetid://103183511164183",
		LightFallback = "rbxthumb://type=Asset&id=132012847432794&w=150&h=150",
		Size = Vector2.new(46, 46),
		Anchor = Vector2.new(0.32, 0.24),
	},
	PointingHand = {
		Image = "rbxassetid://97095486150721",
		Fallback = "rbxthumb://type=Asset&id=86106734558721&w=150&h=150",
		Size = Vector2.new(38, 38),
		Anchor = Vector2.new(0.36, 0.16),
	},
	OpenHand = {
		Image = "rbxassetid://115567332843280",
		Fallback = "rbxthumb://type=Asset&id=130877802724091&w=150&h=150",
		Size = Vector2.new(38, 38),
		Anchor = Vector2.new(0.5, 0.5),
	},
	ClosedHand = {
		Image = "rbxassetid://71670544754732",
		Fallback = "rbxthumb://type=Asset&id=123522601687931&w=150&h=150",
		Size = Vector2.new(36, 36),
		Anchor = Vector2.new(0.5, 0.5),
	},
	IBeam = {
		Image = "rbxassetid://100198674007590",
		Fallback = "rbxthumb://type=Asset&id=100269176032261&w=150&h=150",
		LightImage = "rbxassetid://81535770602642",
		LightFallback = "rbxthumb://type=Asset&id=107161185736754&w=150&h=150",
		Size = Vector2.new(36, 36),
		Anchor = Vector2.new(0.5, 0.5),
	},
	Crosshair = {
		Image = "rbxassetid://71757030577518",
		Fallback = "rbxthumb://type=Asset&id=81344339903452&w=150&h=150",
		LightImage = "rbxassetid://95462472020429",
		LightFallback = "rbxthumb://type=Asset&id=75031354600767&w=150&h=150",
		Size = Vector2.new(34, 34),
		Anchor = Vector2.new(0.5, 0.5),
	},
	Disappearing = {
		Image = "rbxassetid://115349950364538",
		Fallback = "rbxthumb://type=Asset&id=125509469256546&w=150&h=150",
		LightImage = "rbxassetid://119837220039681",
		LightFallback = "rbxthumb://type=Asset&id=94141545049837&w=150&h=150",
		Size = Vector2.new(40, 40),
		Anchor = Vector2.new(0.24, 0.15),
	},
}

local bindings = setmetatable({}, { __mode = "k" })
local hovered = setmetatable({}, { __mode = "k" })
local surfaces = setmetatable({}, { __mode = "k" })

local activeGui = nil
local cursorImg = nil
local activeKind = nil
local activeIsLight = false
local isLightTheme = false
local dragKind = nil
local dragKey = nil
local hidingNative = false
local prevMouseIconEnabled = true

local function isAncestryVisible(inst)
	local cur = inst
	while cur do
		if cur:IsA("ScreenGui") then
			return cur.Enabled and cur.Parent ~= nil
		elseif cur:IsA("GuiObject") then
			if not cur.Visible then
				return false
			end
		end
		cur = cur.Parent
	end
	return false
end

local function screenToAbs(screenGui, gm)
	if not screenGui then
		return gm
	end
	local inset = screenGui.IgnoreGuiInset and Vector2.zero or GuiService:GetGuiInset()
	return gm + screenGui.AbsolutePosition - inset
end

local function pointInObj(obj, mp)
	if not obj or not obj.Parent then
		return false
	end
	local ap = obj.AbsolutePosition
	local as = obj.AbsoluteSize
	if as.X <= 0 or as.Y <= 0 then
		return false
	end
	return mp.X >= ap.X and mp.X <= ap.X + as.X and mp.Y >= ap.Y and mp.Y <= ap.Y + as.Y
end

local function getDepth(inst)
	local d = 0
	local cur = inst
	while cur do
		d += 1
		cur = cur.Parent
	end
	return d
end

local function restoreNativeCursor()
	if cursorImg then
		cursorImg.Visible = false
	end
	if hidingNative then
		hidingNative = false
		pcall(function()
			UserInputService.MouseIconEnabled = prevMouseIconEnabled ~= false
		end)
	end
end

function Pointer.SetEnabled(on)
	Pointer.Enabled = on ~= false
	if not Pointer.Enabled then
		restoreNativeCursor()
	end
end

function Pointer.RegisterSurface(guiObject, opts)
	if typeof(guiObject) ~= "Instance" then
		return
	end
	surfaces[guiObject] = opts or true
	guiObject.Destroying:Connect(function()
		surfaces[guiObject] = nil
	end)
end

function Pointer.Bind(guiObject, kindOrFn)
	if typeof(guiObject) ~= "Instance" or not guiObject:IsA("GuiObject") then
		return
	end
	local hadBinding = bindings[guiObject] ~= nil
	bindings[guiObject] = kindOrFn
	if not hadBinding then
		guiObject.MouseEnter:Connect(function()
			hovered[guiObject] = true
		end)
		guiObject.MouseLeave:Connect(function()
			hovered[guiObject] = nil
		end)
		guiObject.Destroying:Connect(function()
			hovered[guiObject] = nil
			bindings[guiObject] = nil
		end)
	end
end

function Pointer.SetDrag(key, kind)
	if kind then
		dragKey = key
		dragKind = kind
	elseif dragKey == key or key == nil then
		dragKey = nil
		dragKind = nil
	end
end

local function applyVisualKind(kind)
	if not cursorImg then
		return
	end
	local spec = Pointer.CURSORS[kind]
	if not spec then
		return
	end
	if activeKind ~= kind or activeIsLight ~= isLightTheme then
		activeKind = kind
		activeIsLight = isLightTheme
		local imgId = (isLightTheme and spec.LightImage) or spec.Image
		local fallbackId = (isLightTheme and spec.LightFallback) or spec.Fallback
		cursorImg.Image = imgId
		cursorImg.AnchorPoint = spec.Anchor
		cursorImg.Size = UDim2.fromOffset(spec.Size.X, spec.Size.Y)
		task.delay(0.5, function()
			if cursorImg and activeKind == kind and activeIsLight == isLightTheme and not cursorImg.IsLoaded then
				cursorImg.Image = fallbackId
			end
		end)
	end
end

function Pointer.SetLightMode(isLight)
	isLightTheme = isLight == true
	if activeKind then
		applyVisualKind(activeKind)
	end
end

local function isOverAnySurface(mp)
	if dragKind then
		return true
	end
	for surf, opts in pairs(surfaces) do
		if typeof(surf) == "Instance" and surf.Parent then
			local checkActive = true
			if type(opts) == "table" and type(opts.IsActive) == "function" then
				checkActive = opts.IsActive()
			end
			if checkActive and isAncestryVisible(surf) then
				if type(opts) == "table" and opts.CheckChildren then
					for _, ch in ipairs(surf:GetChildren()) do
						if ch:IsA("GuiObject") and ch.Visible and pointInObj(ch, mp) then
							return true
						end
					end
				elseif pointInObj(surf, mp) then
					return true
				end
			end
		else
			surfaces[surf] = nil
		end
	end
	return false
end

local function resolveHoveredKind(mp)
	if dragKind then
		return dragKind
	end
	local bestKind = nil
	local bestZ = -math.huge
	local bestDepth = -1
	local bestArea = math.huge

	for obj in pairs(hovered) do
		local kindOrFn = bindings[obj]
		if not kindOrFn or not obj.Parent or not isAncestryVisible(obj) or not pointInObj(obj, mp) then
			hovered[obj] = nil
		else
			local resolved = type(kindOrFn) == "function" and kindOrFn(obj) or kindOrFn
			if resolved then
				local z = obj.ZIndex
				local depth = getDepth(obj)
				local as = obj.AbsoluteSize
				local area = as.X * as.Y
				if z > bestZ or (z == bestZ and (depth > bestDepth or (depth == bestDepth and area < bestArea))) then
					bestZ = z
					bestDepth = depth
					bestArea = area
					bestKind = resolved
				end
			end
		end
	end

	return bestKind or "Default"
end

function Pointer.Init(screenGui, trove)
	activeGui = screenGui
	activeKind = nil
	dragKey = nil
	dragKind = nil
	table.clear(hovered)

	local layer = InstanceUtil.Create("Frame", {
		Name = "ApplePointerLayer",
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		ClipsDescendants = false,
		ZIndex = 9990,
		Parent = screenGui,
	})

	cursorImg = InstanceUtil.Create("ImageLabel", {
		Name = "ApplePointerCursor",
		Size = UDim2.fromOffset(38, 38),
		AnchorPoint = Vector2.new(0.36, 0.16),
		Position = UDim2.fromOffset(-100, -100),
		BackgroundTransparency = 1,
		Image = Pointer.CURSORS.PointingHand.Image,
		ScaleType = Enum.ScaleType.Fit,
		Visible = false,
		Active = false,
		ZIndex = 9999,
		Parent = layer,
	})

	-- Preload all macOS pointer textures asynchronously for zero-flicker switching
	task.spawn(function()
		local preloadImgs = {}
		for name, spec in pairs(Pointer.CURSORS) do
			for _, uri in ipairs({ spec.Image, spec.LightImage }) do
				if uri then
					local img = Instance.new("ImageLabel")
					img.Name = "Preload_" .. name
					img.Size = UDim2.fromOffset(1, 1)
					img.Position = UDim2.fromOffset(-20, -20)
					img.BackgroundTransparency = 1
					img.ImageTransparency = 1
					img.Image = uri
					img.Parent = layer
					table.insert(preloadImgs, img)
				end
			end
		end
		pcall(function()
			ContentProvider:PreloadAsync(preloadImgs)
		end)
		for _, img in ipairs(preloadImgs) do
			if img.Parent then
				img:Destroy()
			end
		end
	end)

	local renderConn = RunService.RenderStepped:Connect(function()
		if not activeGui or not activeGui.Parent or not Pointer.Enabled then
			restoreNativeCursor()
			return
		end
		if UserInputService.MouseBehavior ~= Enum.MouseBehavior.Default then
			restoreNativeCursor()
			return
		end

		local gm = UserInputService:GetMouseLocation()
		local mp = screenToAbs(activeGui, gm)
		if not isOverAnySurface(mp) then
			restoreNativeCursor()
			return
		end

		local kind = resolveHoveredKind(mp)
		if kind == "Default" or not Pointer.CURSORS[kind] then
			restoreNativeCursor()
			return
		end

		if not hidingNative then
			local ok, cur = pcall(function()
				return UserInputService.MouseIconEnabled
			end)
			prevMouseIconEnabled = ok and cur or true
			hidingNative = true
			pcall(function()
				UserInputService.MouseIconEnabled = false
			end)
		end

		applyVisualKind(kind)
		cursorImg.Position = UDim2.fromOffset(gm.X + (activeGui.IgnoreGuiInset and 0 or -GuiService:GetGuiInset().X), gm.Y + (activeGui.IgnoreGuiInset and 0 or -GuiService:GetGuiInset().Y))
		cursorImg.Visible = true
	end)

	if trove then
		trove:Add(renderConn)
		trove:Add(restoreNativeCursor)
	end
end

return Pointer
