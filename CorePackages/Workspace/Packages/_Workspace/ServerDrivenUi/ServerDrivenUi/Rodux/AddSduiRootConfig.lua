local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent
local makeActionCreator = require(parent.Rodux).makeActionCreator

local SduiCoreSystem = require(parent.SduiCoreSystem)

return makeActionCreator(
	script.Name,
	function(page: string, rootConfig, dataUpdatedTimestamp: number, expectedSduiFeedItems, customFeedStoreKey: string?)
		return {
			page = page,
			rootConfig = rootConfig,
			dataUpdatedTimestamp = dataUpdatedTimestamp,
			expectedSduiFeedItems = expectedSduiFeedItems,
			customFeedStoreKey = customFeedStoreKey,
		}
	end
)