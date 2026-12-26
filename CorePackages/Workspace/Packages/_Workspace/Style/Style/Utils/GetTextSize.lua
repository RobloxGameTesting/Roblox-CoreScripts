local Style = script:FindFirstAncestor("Style")
local parent = Style.Parent

local UIBlox = require(parent.UIBlox)
local textGetTextSize = UIBlox.Core.Text.GetTextSize

local vector2 = Vector2.new(2, 2)

local function getTextSize(p: string, p2: number, p3, vector2_2: Vector2, p4)
	local textSize = textGetTextSize(p, p2, p3, vector2_2)
	if p4 ~= nil and p4.addTemporaryPadding == false then
		return textSize - vector2
	end
	return textSize
end

return getTextSize