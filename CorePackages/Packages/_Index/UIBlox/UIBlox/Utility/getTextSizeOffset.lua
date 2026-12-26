local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local Foundation = require(parent3.Foundation)
local getTextSizeOffset = Foundation.Utility.getTextSizeOffset

return function(_)
	local textSizeOffset = getTextSizeOffset()
	return textSizeOffset ~= nil, textSizeOffset
end