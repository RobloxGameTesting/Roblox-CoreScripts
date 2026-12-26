local parent = script.Parent
local AspectRatioMode = require(parent.Enum.AspectRatioMode)

local aspectRatios = {
	[AspectRatioMode.Wide] = 0.5625,
	[AspectRatioMode.Square] = 1,
}

local function getAspectRatio(key)
	local aspectRatio = aspectRatios[key]
	if not aspectRatio then
		error("Unkown aspect ratio " .. tostring(key))
	end
	return aspectRatio
end

return getAspectRatio