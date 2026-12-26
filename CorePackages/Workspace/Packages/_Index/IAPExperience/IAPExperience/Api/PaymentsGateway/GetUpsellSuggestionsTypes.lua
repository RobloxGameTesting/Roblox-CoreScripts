local BadgeType = require(script.Parent.Parent.Parent.Enums.BadgeType)
local VirtualItemBadgeType = require(script.Parent.Parent.Parent.Enums.VirtualItemBadgeType)

local experimentVariant = { PlusPromotion = "plusPromotion" }

local function normalizeExperimentVariant(plusPromotion): string?
	return plusPromotion == experimentVariant.PlusPromotion and "plusPromotion" or nil
end

return {
	ExperimentVariant = experimentVariant,
	normalizeExperimentVariant = normalizeExperimentVariant,
}