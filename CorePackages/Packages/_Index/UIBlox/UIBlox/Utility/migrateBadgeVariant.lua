local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local Foundation = require(parent3.Foundation)
local Flags = Foundation.Utility.Flags
local StatusIndicatorVariant = Foundation.Enums.StatusIndicatorVariant
local BadgeVariant = require(parent2.App.Indicator.Enum.BadgeVariant)

local function migrateBadgeVariantToStatusIndicatorVariant(p)
	if Flags.FoundationStatusIndicatorVariantExperiment then
		if p == BadgeVariant.Alert then
			return StatusIndicatorVariant.Alert
		end
		return StatusIndicatorVariant.Contrast_Experiment
	end
	return StatusIndicatorVariant.Emphasis
end

return migrateBadgeVariantToStatusIndicatorVariant