local PhoneUpsell = script:FindFirstAncestor("PhoneUpsell")
local parent = PhoneUpsell.Parent
local Cryo = require(parent.Cryo)

local function mergeProps(a, b)
	return Cryo.Dictionary.join(a, b)
end

return mergeProps