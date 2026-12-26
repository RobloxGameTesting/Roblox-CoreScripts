local Foundation = script:FindFirstAncestor("Foundation")
local parent = script.Parent
local foundationParent = Foundation.Parent

local BuilderIcons = require(foundationParent.BuilderIcons)
local uiblox = BuilderIcons.Migration.uiblox

local isBuilderIcon = require(parent.isBuilderIcon)

local function isMigrated(key: string): boolean -- 2 equivalent calls inferred from this helper
	return uiblox[key] ~= nil
end
local function isBuilderOrMigratedIcon(p: string)
	return isBuilderIcon(p) or isMigrated(p) -- inferred equivalent call
end

local function normalizeIconName(name: string)
	if isMigrated(name) then -- inferred equivalent call
		local entry = uiblox[name]
		return { name = entry.name, variant = entry.variant }
	end
	return { name = name, variant = nil }
end

return {
	isMigrated = isMigrated,
	isBuilderOrMigratedIcon = isBuilderOrMigratedIcon,
	normalizeIconName = normalizeIconName,
}