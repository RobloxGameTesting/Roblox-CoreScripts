local parent = script.Parent
local parent2 = parent.Parent

local MockableProxyServices = require(parent2.MockableProxyServices)

local function readCachedAdConsentRegion()
	return MockableProxyServices.AppStorageService:GetItem("CountryCode")
end

return readCachedAdConsentRegion