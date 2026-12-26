local InExperienceShop = script:FindFirstAncestor("InExperienceShop")

local getInExperienceShopStore = require(InExperienceShop.Stores.getInExperienceShopStore)

local function setOpenedFromBuyRobux(openedFromBuyRobux: boolean)
	local result = getInExperienceShopStore(false)
	result.setOpenedFromBuyRobux(openedFromBuyRobux)
end

return setOpenedFromBuyRobux