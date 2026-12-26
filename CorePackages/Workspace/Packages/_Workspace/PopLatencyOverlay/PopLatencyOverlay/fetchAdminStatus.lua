local function fetchAdminStatus(profileId, object, object2, text): boolean
	local result = string.match(text, "^https?://[^.]+%.([^/]+)")
	if result == nil then
		return false
	end

	local text2 = string.format("https://apis.%s/profile-platform-api/v1/profiles/get", result)
	local json = object2:JSONEncode({
		profileType = "User",
		profileId = tostring(profileId),
		components = {
			{ component = "UserProfileHeader" },
		},
		includeComponentOrdering = false,
	})
	local json2 = object:PostAsyncFullUrl(
		text2,
		json,
		Enum.ThrottlingPriority.Default,
		Enum.HttpContentType.ApplicationJson,
		Enum.HttpRequestType.Players
	)
	local decoded = object2:JSONDecode(json2)
	local userProfileHeader
	if type(decoded) == "table" and type(decoded.components) == "table" then
		userProfileHeader = decoded.components.UserProfileHeader
	end

	return type(userProfileHeader) == "table" and userProfileHeader.isRobloxAdmin == true
end

return fetchAdminStatus