local AppStorageService = game:GetService("AppStorageService")
game:DefineFastFlag("EnableContactInvitesForNonPhoneVerifiedForAll", false)
game:DefineFastInt("EnableContactInvitesForNonPhoneVerifiedRollout", 0)

return function(p)
	local v = AppStorageService
	if p then
		v = p
	end
	local appInstallationId = v:GetItem("AppInstallationId")

	local typeName = typeof(appInstallationId)

	if typeName == "number" then
		return appInstallationId
	end

	if typeName == "string" then
		if string.len(appInstallationId) <= 0 then
			return nil
		end

		return tonumber(string.sub(appInstallationId, -2))
	end

	return nil
end