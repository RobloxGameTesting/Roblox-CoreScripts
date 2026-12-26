local ColorUtility = {}

function ColorUtility.Color3FromString(text): Color3
	local v, v2, v3 = unpack(text:split("/"))
	return Color3.fromRGB(tonumber(v), tonumber(v2), tonumber(v3))
end

return ColorUtility