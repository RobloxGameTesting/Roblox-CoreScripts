local HttpService = game:GetService("HttpService")

local InExperienceShop = script:FindFirstAncestor("InExperienceShop")
local parent = InExperienceShop.Parent

local Promise = require(parent.Promise)
local Types = require(InExperienceShop.Types)
local fetchShopItemIds = require(script.Parent.fetchShopItemIds)
local buildShopDataFromWidgets = require(script.Parent.buildShopDataFromWidgets)

local function fetchShopWidgetsOnly()
	local guid = HttpService:GenerateGUID(false)
	return fetchShopItemIds(guid):andThen(function(p)
		return buildShopDataFromWidgets(p, nil)
	end)
end

return fetchShopWidgetsOnly