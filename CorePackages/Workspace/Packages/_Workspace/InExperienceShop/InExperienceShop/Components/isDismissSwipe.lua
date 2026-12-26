local InExperienceShop = script:FindFirstAncestor("InExperienceShop")

local FIntFreeTrialTopBarChipSwipeThreshold = require(InExperienceShop.Flags.FIntFreeTrialTopBarChipSwipeThreshold)

local function isDismissSwipe(value: number, value2: number): boolean
	return math.abs(value) >= FIntFreeTrialTopBarChipSwipeThreshold and math.abs(value) > math.abs(value2)
end

return isDismissSwipe