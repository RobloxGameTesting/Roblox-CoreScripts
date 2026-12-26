local AvatarExperienceProfilePictureEditor = script:FindFirstAncestor("AvatarExperienceProfilePictureEditor")
local parent = AvatarExperienceProfilePictureEditor.Parent

local Promise = require(parent.Promise)

local parseUserAvatarConfigurationsV4 = require(AvatarExperienceProfilePictureEditor.Shared.parseUserAvatarConfigurationsV4).parseUserAvatarConfigurationsV4
local parseCloseupCameraConfig = require(AvatarExperienceProfilePictureEditor.Shared.parseCloseupCameraConfig)
local userAvatarConfigurationsApi = require(script.Parent.userAvatarConfigurationsApi)

local valuesByKey = {}
local dict = {}

local function normalizeSelectionTypes(value) -- 1 equivalent call inferred from this helper
	if typeof(value) == "string" then
		return { value }
	end

	local clone = table.clone(value)
	table.sort(clone)
	return clone
end

local function buildCacheKey(p: string, value): string -- 1 equivalent call inferred from this helper
	return `{p}:{table.concat(normalizeSelectionTypes(value), ",")}` -- inferred equivalent call
end

local function clearCacheEntry(text: string) -- 1 equivalent call inferred from this helper
	valuesByKey[text] = nil
	dict[text] = nil
end

local function invalidate(p: string)
	local text = `{p}:`
	for text2 in valuesByKey do
		if string.sub(text2, 1, #text) == text then
			clearCacheEntry(text2) -- inferred equivalent call
		end
	end
end

local function fetchCached(p, p2: string, p3)
	local value = p3 or userAvatarConfigurationsApi.DEFAULT_SELECTION_TYPES
	local cacheKey = buildCacheKey(p2, value) -- inferred equivalent call
	local value2 = valuesByKey[cacheKey]
	if value2 then
		return Promise.resolve(value2)
	end

	local entry = dict[cacheKey]
	if entry then
		return entry
	end

	local result = userAvatarConfigurationsApi.fetchUserAvatarConfigurations(p, p2, value)
		:andThen(function(response)
			local v = {
				response = response,
				parsed = parseUserAvatarConfigurationsV4(response.responseBody),
			}
			valuesByKey[cacheKey] = v
			dict[cacheKey] = nil
			return v
		end)
		:catch(function(err)
			dict[cacheKey] = nil
			return Promise.reject(err)
		end)

	dict[cacheKey] = result
	return result
end

local function clearCacheForTests()
	table.clear(valuesByKey)
	table.clear(dict)
end

return {
	buildCacheKey = buildCacheKey,
	fetchCached = fetchCached,
	invalidate = invalidate,
	clearCacheForTests = clearCacheForTests,
}