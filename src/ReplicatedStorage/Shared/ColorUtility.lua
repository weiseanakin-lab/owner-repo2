local ColorUtility = {}

function ColorUtility.HSVToRGB(hue, saturation, value)
	hue = (hue % 360) / 60
	saturation = math.max(0, math.min(1, saturation))
	value = math.max(0, math.min(1, value))
	local sector = math.floor(hue)
	local fraction = hue - sector
	local p = value * (1 - saturation)
	local q = value * (1 - saturation * fraction)
	local t = value * (1 - saturation * (1 - fraction))
	local red, green, blue
	if sector == 0 then
		red, green, blue = value, t, p
	elseif sector == 1 then
		red, green, blue = q, value, p
	elseif sector == 2 then
		red, green, blue = p, value, t
	elseif sector == 3 then
		red, green, blue = p, q, value
	elseif sector == 4 then
		red, green, blue = t, p, value
	else
		red, green, blue = value, p, q
	end
	return Color3.new(red, green, blue)
end

function ColorUtility.FromTable(color)
	return Color3.new(color[1] / 255, color[2] / 255, color[3] / 255)
end

return ColorUtility
