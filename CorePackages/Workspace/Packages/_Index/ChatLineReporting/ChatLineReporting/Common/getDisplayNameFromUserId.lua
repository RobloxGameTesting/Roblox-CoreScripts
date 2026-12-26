local UserService = game:GetService("UserService")

function getDisplayNameFromUserId(p: string)
	local success, result = pcall(function()
		return UserService:GetUserInfosByUserIdsAsync({ tonumber(p) })[1]
	end)
	if success then
		return result.DisplayName
	end
	return ""
end

return getDisplayNameFromUserId