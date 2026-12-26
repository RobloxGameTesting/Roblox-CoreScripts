local InExperienceShop = script:FindFirstAncestor("InExperienceShop")
local parent = InExperienceShop.Parent

local Promise = require(parent.Promise)
local MockShopData = require(InExperienceShop.Mocks.MockShopData)
local Types = require(InExperienceShop.Types)

local function fetchShopData()
	return MockShopData.getShopData()
end

return fetchShopData