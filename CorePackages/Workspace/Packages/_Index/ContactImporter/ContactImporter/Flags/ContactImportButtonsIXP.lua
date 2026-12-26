local ContactImporter = script:FindFirstAncestor("ContactImporter")
local parent = ContactImporter.Parent
local RoactAppExperiment = require(parent.RoactAppExperiment)
local defineFastString = game:DefineFastString("ContactImportLayer", "Social.ContactList")

local defineFastString2 = game:DefineFastString(
	"ContactImportGreenFindFriendsButtonExperimentVariable",
	"green_find_friends_button"
)

local defineFastString3 = game:DefineFastString(
	"ContactImportRemoveCloseButtonExperimentVariable",
	"remove_close_button"
)

local useUserExperiment = RoactAppExperiment.useUserExperiment

local function isGreenFindFriendsButtonExperimentEnabled(options): boolean
	options = options or {}
	local option = options[defineFastString] or {}
	return option[defineFastString2] == true
end

local function isRemoveCloseButtonExperimentEnabled(options): boolean
	options = options or {}
	local option = options[defineFastString] or {}
	return option[defineFastString3] == true
end

return {
	isGreenFindFriendsButtonExperimentEnabled = isGreenFindFriendsButtonExperimentEnabled,
	isRemoveCloseButtonExperimentEnabled = isRemoveCloseButtonExperimentEnabled,
	useIsGreenFindFriendsButtonExperimentEnabled = function(p)
		return useUserExperiment({ defineFastString }, isGreenFindFriendsButtonExperimentEnabled, p.isExposureEnabled)
	end,
	useIsRemoveCloseButtonExperimentEnabled = function(p)
		return useUserExperiment({ defineFastString }, isRemoveCloseButtonExperimentEnabled, p.isExposureEnabled)
	end,
}