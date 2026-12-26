game:DefineFastString("DiscoverabilityUpsellNonPrefillDiscoverableUserIdsWhitelist", "")

return {
	isWhitelistedUserId = function(p): boolean
		local discoverabilityUpsellNonPrefillDiscoverableUserIdsWhitelist = game:GetFastString("DiscoverabilityUpsellNonPrefillDiscoverableUserIdsWhitelist")
		for match in string.gmatch(discoverabilityUpsellNonPrefillDiscoverableUserIdsWhitelist, "[^,]+") do
			if tostring(p) == match then
				return true
			end
		end
		return false
	end,
}