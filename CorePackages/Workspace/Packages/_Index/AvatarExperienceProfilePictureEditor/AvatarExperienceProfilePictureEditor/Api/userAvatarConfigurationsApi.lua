local AvatarExperienceProfilePictureEditor = script:FindFirstAncestor("AvatarExperienceProfilePictureEditor")
local parent = AvatarExperienceProfilePictureEditor.Parent

local Http = require(parent.Http)
local Enums = require(AvatarExperienceProfilePictureEditor.Common.Enums)

local list = { "ProfileFrame", "ThumbnailCustomizations" }

local function appendSelectionTypeQueryParams(list, value) -- 1 equivalent call inferred from this helper
	if typeof(value) == "string" then
		table.insert(list, `selectionTypes={value}`)
		return
	end

	for _, v in value do
		table.insert(list, `selectionTypes={v}`)
	end
end

local function buildUserAvatarConfigurationsUrl(p: string, userId): string
	local list2 = {}
	appendSelectionTypeQueryParams(list2, userId or list) -- inferred equivalent call
	return `{Http.Url.AVATAR_URL}v4/avatar/users/{p}?{table.concat(list2, "&")}`
end

local function fetchUserAvatarConfigurations(callback, userId: string, p)
	local userAvatarConfigurationsUrl = buildUserAvatarConfigurationsUrl(userId, p)
	return callback(userAvatarConfigurationsUrl, Enums.RequestMethods.GET)
end

return {
	DEFAULT_SELECTION_TYPES = list,
	buildUserAvatarConfigurationsUrl = buildUserAvatarConfigurationsUrl,
	fetchUserAvatarConfigurations = fetchUserAvatarConfigurations,
}