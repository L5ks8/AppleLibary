--!nocheck
-- Utils/Instance.lua: Safe Roblox Instance creation and Apple-style UI modifier helpers

local InstanceUtil = {}

function InstanceUtil.Create(className, props, children)
	local inst = Instance.new(className)
	local parent = nil

	if props then
		for k, v in pairs(props) do
			if k == "Parent" then
				parent = v
			else
				inst[k] = v
			end
		end
	end

	if children then
		for _, child in ipairs(children) do
			if typeof(child) == "Instance" then
				child.Parent = inst
			end
		end
	end

	if parent then
		inst.Parent = parent
	end

	return inst
end

function InstanceUtil.AddCorner(parent, radius)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius or 10)
	corner.Parent = parent
	return corner
end

function InstanceUtil.AddPadding(parent, top, right, bottom, left)
	local t = top or 0
	local r = right ~= nil and right or t
	local b = bottom ~= nil and bottom or t
	local l = left ~= nil and left or r
	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0, t)
	pad.PaddingRight = UDim.new(0, r)
	pad.PaddingBottom = UDim.new(0, b)
	pad.PaddingLeft = UDim.new(0, l)
	pad.Parent = parent
	return pad
end

function InstanceUtil.AddStroke(parent, color, thickness, transparency)
	local stroke = Instance.new("UIStroke")
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Color = color or Color3.fromRGB(255, 255, 255)
	stroke.Thickness = thickness or 1
	stroke.Transparency = transparency ~= nil and transparency or 0.88
	stroke.Parent = parent
	return stroke
end

function InstanceUtil.AddListLayout(parent, padding, fillDirection, sortOrder, hAlign, vAlign)
	local list = Instance.new("UIListLayout")
	list.Padding = UDim.new(0, padding or 6)
	list.FillDirection = fillDirection or Enum.FillDirection.Vertical
	list.SortOrder = sortOrder or Enum.SortOrder.LayoutOrder
	if hAlign then
		list.HorizontalAlignment = hAlign
	end
	if vAlign then
		list.VerticalAlignment = vAlign
	end
	list.Parent = parent
	return list
end

return InstanceUtil
