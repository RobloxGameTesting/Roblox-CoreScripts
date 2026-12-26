local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent
local BuilderIcons = require(parent.BuilderIcons)

local Migration = BuilderIcons.Migration

local function migrateIconName(key: string)
	return Migration.uiblox[key]
end

return migrateIconName