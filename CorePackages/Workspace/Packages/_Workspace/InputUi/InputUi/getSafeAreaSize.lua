local parent = script.Parent
local parent2 = parent.Parent

local ArgCheck = require(parent2.ArgCheck)
local Display = require(parent2.Display)
local FFlagExtendScrollingFramesBySafeInsets = require(parent2.SharedFlags).FFlagExtendScrollingFramesBySafeInsets

local function getSafeAreaSize(vector, data, flag: boolean?): UDim2
	assert(typeof(vector) == "Vector2", "getSafeAreaSize expects screenSize to be a Vector2")
	assert(type(data) == "table", "getSafeAreaSize expects guiInset to be a table")
	ArgCheck.isNonNegativeNumber(data.left, "getSafeAreaSize: guiInset.left")
	ArgCheck.isNonNegativeNumber(data.right, "getSafeAreaSize: guiInset.right")
	ArgCheck.isNonNegativeNumber(data.top, "getSafeAreaSize: guiInset.top")
	ArgCheck.isNonNegativeNumber(data.bottom, "getSafeAreaSize: guiInset.bottom")

	local xOffset = vector.X - data.left - data.right
	local yOffset = vector.Y - data.top - data.bottom

	if flag then
		ArgCheck.isNonNegativeNumber(xOffset, "getSafeAreaSize: safeAreaWidth")
		ArgCheck.isNonNegativeNumber(yOffset, "getSafeAreaSize: safeAreaHeight")
		return UDim2.new(0, xOffset, 0, yOffset)
	end

	if FFlagExtendScrollingFramesBySafeInsets then
		local deviceSafePadding = Display.GetDisplayStore().getDeviceSafePadding()
		xOffset -= deviceSafePadding.left + deviceSafePadding.right
		yOffset -= deviceSafePadding.top + deviceSafePadding.bottom
	end

	ArgCheck.isNonNegativeNumber(xOffset, "getSafeAreaSize: safeAreaWidth")
	ArgCheck.isNonNegativeNumber(yOffset, "getSafeAreaSize: safeAreaHeight")

	return UDim2.new(0, xOffset, 0, yOffset)
end

return getSafeAreaSize