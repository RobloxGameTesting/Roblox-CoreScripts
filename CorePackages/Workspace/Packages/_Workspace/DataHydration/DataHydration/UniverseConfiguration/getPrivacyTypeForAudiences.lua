local DataHydration = script:FindFirstAncestor("DataHydration")

local Audience = require(DataHydration.UniverseActivation.UniverseActivationStoreTypes).Audience
local UniverseConfigurationStoreTypes = require(script.Parent.UniverseConfigurationStoreTypes)

local PrivacyType = UniverseConfigurationStoreTypes.PrivacyType

local list = {
	{ audience = Audience.Public, privacyType = PrivacyType.Public },
	{ audience = Audience.Friends, privacyType = PrivacyType.FriendsOnly },
}

return function(list2)
	for _, item in list do
		if table.find(list2, item.audience) then
			return item.privacyType
		end
	end

	return PrivacyType.Private
end