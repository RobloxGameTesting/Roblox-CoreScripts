local ExperienceStoreServerDrivenUi = script:FindFirstAncestor("ExperienceStoreServerDrivenUi")

local GameItemType = require(ExperienceStoreServerDrivenUi.Utils.GameItemType)

local function getGameItemDetailsPageKey(p, p2: string): string
	return `GameItemDetails_{p}_{p2}`
end

return getGameItemDetailsPageKey