local ExperienceStoreServerDrivenUi = script:FindFirstAncestor("ExperienceStoreServerDrivenUi")
local parent = ExperienceStoreServerDrivenUi.Parent

local AppPage = require(parent.RobloxAppEnums).AppPage
local SduiSharedUtilities = require(parent.SduiSharedUtilities)
local SduiLoadTimer = SduiSharedUtilities.SduiLoadTimer
local GameItemType = require(ExperienceStoreServerDrivenUi.Utils.GameItemType)
local fetchGameItemDetailsPageIfNeeded = require(ExperienceStoreServerDrivenUi.Api.fetchGameItemDetailsPageIfNeeded)

local function navigateToGameItemDetails(p, data)
	local loadTimer = SduiLoadTimer.createLoadTimer(AppPage.GameItemDetails)
	loadTimer.start("navigate")

	fetchGameItemDetailsPageIfNeeded(data, loadTimer, true)

	p.push(AppPage.GameItemDetails, {
		itemType = data.itemType,
		itemId = data.itemId,
		universeId = data.universeId,
		pageTimer = loadTimer,
	})
end

return navigateToGameItemDetails