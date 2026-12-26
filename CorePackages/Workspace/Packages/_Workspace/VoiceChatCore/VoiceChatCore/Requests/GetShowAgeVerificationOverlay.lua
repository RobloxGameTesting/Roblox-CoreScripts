local VoiceChatCore = script:FindFirstAncestor("VoiceChatCore")
local Constants = require(VoiceChatCore.Constants)

local function createQueryParams(items)
	local text = ""
	local count = 0
	for k, item in items do
		text ..= (count > 0 and "&" or "") .. k .. "=" .. item
		count += 1
	end
	return count == 0 and "" or "?" .. text
end

return function(callback, value: string, placeId: string, flag: boolean?)
	assert(type(placeId) == "string", "GetShowAgeVerificationOverlay request expects placeId to be a string")
	assert(type(value) == "string", "GetShowAgeVerificationOverlay request expects universeId to be a string")
	assert(
		type(flag) == "boolean" or type(flag) == "nil",
		"GetShowAgeVerificationOverlay request expects hasMicPermissions to be a boolean or nil"
	)

	local items = ({})
	if flag ~= nil then
		items.userHasDisabledMicDevicePermissions = tostring(not flag)
	end
	if placeId ~= "" and placeId ~= nil then
		items.placeId = placeId
	end

	local text = string.format(
		"%s/v1/settings/verify/show-age-verification-overlay/%s%s",
		Constants.VOICE_URL,
		value,
		createQueryParams(items)
	)

	return callback(text, "GET")
end