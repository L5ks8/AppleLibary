--!nocheck
-- Utils/Icons.lua: Pure-geometry macOS vector icons built from Frame primitives

local InstanceUtil = require("Utils/Instance")

local Icons = {}

local function makeContainer(parent, name, size, zIndex)
	local sz = size or 16
	return InstanceUtil.Create("Frame", {
		Name = name,
		Size = UDim2.new(0, sz, 0, sz),
		BackgroundTransparency = 1,
		ZIndex = zIndex or 24,
		Parent = parent,
	})
end

function Icons.Chevron(parent, color, size, zIndex)
	local sz = size or 14
	local holder = makeContainer(parent, "Icon_Chevron", sz, zIndex)
	local thickness = math.max(1.8, sz * 0.14)
	local armLen = math.round(sz * 0.48)
	local z = (zIndex or 24) + 1

	local leftArm = InstanceUtil.Create("Frame", {
		Name = "LeftArm",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, -math.round(sz * 0.15), 0.5, 0),
		Size = UDim2.new(0, armLen, 0, thickness),
		BackgroundColor3 = color or Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		Rotation = 42,
		ZIndex = z,
		Parent = holder,
	})
	InstanceUtil.AddCorner(leftArm, 2)

	local rightArm = InstanceUtil.Create("Frame", {
		Name = "RightArm",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, math.round(sz * 0.15), 0.5, 0),
		Size = UDim2.new(0, armLen, 0, thickness),
		BackgroundColor3 = color or Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		Rotation = -42,
		ZIndex = z,
		Parent = holder,
	})
	InstanceUtil.AddCorner(rightArm, 2)

	return holder, { leftArm, rightArm }
end

function Icons.ChevronLeft(parent, color, size, zIndex)
	local holder, parts = Icons.Chevron(parent, color, size, zIndex)
	holder.Name = "Icon_ChevronLeft"
	holder.Rotation = 90
	return holder, parts
end

function Icons.ArrowRight(parent, color, size, zIndex)
	local holder, parts = Icons.Chevron(parent, color, size, zIndex)
	holder.Name = "Icon_ArrowRight"
	holder.Rotation = -90
	return holder, parts
end

function Icons.DoubleChevron(parent, color, size, zIndex)
	local sz = size or 12
	local holder = makeContainer(parent, "Icon_DoubleChevron", sz, zIndex)
	local z = (zIndex or 24) + 1
	local miniSize = math.max(8, math.round(sz * 0.72))

	local upChevron, upParts = Icons.Chevron(holder, color, miniSize, z)
	upChevron.AnchorPoint = Vector2.new(0.5, 0.5)
	upChevron.Position = UDim2.new(0.5, 0, 0.28, 0)
	upChevron.Rotation = 180

	local downChevron, downParts = Icons.Chevron(holder, color, miniSize, z)
	downChevron.AnchorPoint = Vector2.new(0.5, 0.5)
	downChevron.Position = UDim2.new(0.5, 0, 0.72, 0)

	local parts = {}
	for _, p in ipairs(upParts) do
		table.insert(parts, p)
	end
	for _, p in ipairs(downParts) do
		table.insert(parts, p)
	end
	return holder, parts
end

function Icons.Checkmark(parent, color, size, zIndex)
	local sz = size or 12
	local holder = makeContainer(parent, "Icon_Checkmark", sz, zIndex)
	local thickness = math.max(1.8, sz * 0.16)
	local z = (zIndex or 24) + 1

	local shortArm = InstanceUtil.Create("Frame", {
		Name = "ShortArm",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.32, 0, 0.58, 0),
		Size = UDim2.new(0, math.round(sz * 0.36), 0, thickness),
		BackgroundColor3 = color or Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		Rotation = 45,
		ZIndex = z,
		Parent = holder,
	})
	InstanceUtil.AddCorner(shortArm, 2)

	local longArm = InstanceUtil.Create("Frame", {
		Name = "LongArm",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.60, 0, 0.48, 0),
		Size = UDim2.new(0, math.round(sz * 0.64), 0, thickness),
		BackgroundColor3 = color or Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		Rotation = -48,
		ZIndex = z,
		Parent = holder,
	})
	InstanceUtil.AddCorner(longArm, 2)

	return holder, { shortArm, longArm }
end

function Icons.Search(parent, color, size, zIndex)
	local sz = size or 12
	local holder = makeContainer(parent, "Icon_Search", sz, zIndex)
	local z = (zIndex or 24) + 1
	local ringSz = math.round(sz * 0.62)

	local ring = InstanceUtil.Create("Frame", {
		Name = "Ring",
		Position = UDim2.new(0, 1, 0, 1),
		Size = UDim2.new(0, ringSz, 0, ringSz),
		BackgroundTransparency = 1,
		ZIndex = z,
		Parent = holder,
	})
	InstanceUtil.AddCorner(ring, ringSz)
	local stroke = InstanceUtil.AddStroke(ring, color or Color3.new(1, 1, 1), 1.4, 0)

	local stem = InstanceUtil.Create("Frame", {
		Name = "Handle",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.76, 0, 0.76, 0),
		Size = UDim2.new(0, math.round(sz * 0.36), 0, 1.8),
		BackgroundColor3 = color or Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		Rotation = 45,
		ZIndex = z,
		Parent = holder,
	})
	InstanceUtil.AddCorner(stem, 2)

	return holder, { ring = ring, stroke = stroke, stem = stem }
end

function Icons.Close(parent, color, size, zIndex)
	local sz = size or 11
	local holder = makeContainer(parent, "Icon_Close", sz, zIndex)
	local thickness = math.max(1.6, sz * 0.15)
	local barLen = math.round(sz * 0.78)
	local z = (zIndex or 24) + 1

	local barA = InstanceUtil.Create("Frame", {
		Name = "BarA",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		Size = UDim2.new(0, barLen, 0, thickness),
		BackgroundColor3 = color or Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		Rotation = 45,
		ZIndex = z,
		Parent = holder,
	})
	InstanceUtil.AddCorner(barA, 2)

	local barB = InstanceUtil.Create("Frame", {
		Name = "BarB",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		Size = UDim2.new(0, barLen, 0, thickness),
		BackgroundColor3 = color or Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		Rotation = -45,
		ZIndex = z,
		Parent = holder,
	})
	InstanceUtil.AddCorner(barB, 2)

	return holder, { barA, barB }
end

function Icons.Minus(parent, color, size, zIndex)
	local sz = size or 12
	local holder = makeContainer(parent, "Icon_Minus", sz, zIndex)
	local bar = InstanceUtil.Create("Frame", {
		Name = "Bar",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		Size = UDim2.new(0, math.round(sz * 0.72), 0, 2),
		BackgroundColor3 = color or Color3.new(1, 1, 1),
		BorderSizePixel = 0,
		ZIndex = (zIndex or 24) + 1,
		Parent = holder,
	})
	InstanceUtil.AddCorner(bar, 2)
	return holder, { bar }
end

function Icons.Bell(parent, color, size, zIndex)
	local sz = size or 16
	local holder = makeContainer(parent, "Icon_Bell", sz, zIndex)
	local z = (zIndex or 24) + 1
	local c = color or Color3.new(1, 1, 1)

	local topKnob = InstanceUtil.Create("Frame", {
		Name = "TopKnob",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0.04, 0),
		Size = UDim2.new(0, math.max(2, math.round(sz * 0.16)), 0, math.max(2, math.round(sz * 0.16))),
		BackgroundColor3 = c,
		BorderSizePixel = 0,
		ZIndex = z,
		Parent = holder,
	})
	InstanceUtil.AddCorner(topKnob, 99)

	local dome = InstanceUtil.Create("Frame", {
		Name = "Dome",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0.14, 0),
		Size = UDim2.new(0, math.round(sz * 0.56), 0, math.round(sz * 0.56)),
		BackgroundColor3 = c,
		BorderSizePixel = 0,
		ZIndex = z,
		Parent = holder,
	})
	InstanceUtil.AddCorner(dome, math.round(sz * 0.28))

	local rim = InstanceUtil.Create("Frame", {
		Name = "Rim",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0.56, 0),
		Size = UDim2.new(0, math.round(sz * 0.76), 0, math.max(3, math.round(sz * 0.18))),
		BackgroundColor3 = c,
		BorderSizePixel = 0,
		ZIndex = z,
		Parent = holder,
	})
	InstanceUtil.AddCorner(rim, 99)

	local clapper = InstanceUtil.Create("Frame", {
		Name = "Clapper",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0.78, 0),
		Size = UDim2.new(0, math.round(sz * 0.22), 0, math.max(2, math.round(sz * 0.14))),
		BackgroundColor3 = c,
		BorderSizePixel = 0,
		ZIndex = z,
		Parent = holder,
	})
	InstanceUtil.AddCorner(clapper, 99)

	return holder, { topKnob, dome, rim, clapper }
end

function Icons.SetColor(iconParts, color)
	if type(iconParts) ~= "table" then
		return
	end
	for _, part in pairs(iconParts) do
		if typeof(part) == "Instance" then
			if part:IsA("UIStroke") then
				part.Color = color
			elseif part:IsA("Frame") then
				part.BackgroundColor3 = color
			end
		end
	end
end

return Icons
