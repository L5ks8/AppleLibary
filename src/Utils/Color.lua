--!nocheck
-- Utils/Color.lua: Color3 interpolation and luminance helpers

local Color = {}

local function clamp01(v)
	if v < 0 then
		return 0
	elseif v > 1 then
		return 1
	end
	return v
end

function Color.Lerp(c1, c2, alpha)
	return c1:Lerp(c2, clamp01(alpha or 0.5))
end

function Color.Brighten(c, amount)
	local a = clamp01(amount or 0.15)
	return Color3.new(
		clamp01(c.R + (1 - c.R) * a),
		clamp01(c.G + (1 - c.G) * a),
		clamp01(c.B + (1 - c.B) * a)
	)
end

function Color.Darken(c, amount)
	local a = clamp01(amount or 0.15)
	return Color3.new(
		clamp01(c.R * (1 - a)),
		clamp01(c.G * (1 - a)),
		clamp01(c.B * (1 - a))
	)
end

function Color.ToHex(c)
	return string.format(
		"#%02X%02X%02X",
		math.clamp(math.round(c.R * 255), 0, 255),
		math.clamp(math.round(c.G * 255), 0, 255),
		math.clamp(math.round(c.B * 255), 0, 255)
	)
end

return Color
