local parent = script.Parent

local FFlagMigrateSduiButton = require(parent.SharedFlags).FFlagMigrateSduiButton
local FFlagMigrateSduiSkeleton = require(parent.SharedFlags).FFlagMigrateSduiSkeleton

return {
	registerFoundationComponents = require(script.System.registerFoundationComponents),

	SduiButton = if FFlagMigrateSduiButton then nil else require(script.Components.SduiButton),
	SduiChip = require(script.Components.SduiChip),

	SduiIcon = require(script.Components.SduiIcon),

	SduiSkeleton = if FFlagMigrateSduiSkeleton then nil else require(script.Components.SduiSkeleton),
	["jest.config"] = script["jest.config"],
}