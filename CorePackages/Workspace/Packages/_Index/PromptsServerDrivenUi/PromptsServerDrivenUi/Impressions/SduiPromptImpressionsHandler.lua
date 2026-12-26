local PromptsServerDrivenUi = script:FindFirstAncestor("PromptsServerDrivenUi")
local parent = PromptsServerDrivenUi.Parent

local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiErrorType = SduiCoreSystem.SduiErrors.SduiErrorType

local ServerTriggeredModalImpressions = require(parent.ServerTriggeredModalImpressions)
local postPromptImpression = ServerTriggeredModalImpressions.postPromptImpression
local sendModalImpressionEvent = ServerTriggeredModalImpressions.sendModalImpressionEvent

local v = {}

local function SduiPromptImpressionsHandler(player, list, list2, _, _: number?)
	list2 = list2 or v

	if #list == 0 or #list2 == 0 then
		player.dependencies.logger.reportError(SduiErrorType.FailedToLogPromptImpressions, {
			name = "SduiPromptImpressionsHandler",
			message = `No entries to log: impressionIndexes={#list}, itemAnalyticsDatas={#list2}`,
		}, player.appPage)
		return
	end

	for _, item in list do
		local item2 = list2[item] or v

		if typeof(item2.promptType) ~= "string" then
			player.dependencies.logger.reportError(SduiErrorType.FailedToLogPromptImpressions, {
				name = "SduiPromptImpressionsHandler",
				message = `Missing promptType at index {item}`,
			}, player.appPage)
		elseif typeof(item2.promptId) ~= "string" then
			player.dependencies.logger.reportError(SduiErrorType.FailedToLogPromptImpressions, {
				name = "SduiPromptImpressionsHandler",
				message = `Missing promptId at index {item}`,
			}, player.appPage)
		else
			postPromptImpression(player.dependencies.networking, item2.promptType, item2.promptId):catch(
				function()
					player.dependencies.logger.reportError(SduiErrorType.FailedToLogPromptImpressions, {
						name = "SduiPromptImpressionsHandler",
						message = `Failed to POST prompt impression for {item2.promptType}`,
					}, player.appPage)
				end
			)

			sendModalImpressionEvent(item2.promptId, item2.promptType)
		end
	end
end

return SduiPromptImpressionsHandler