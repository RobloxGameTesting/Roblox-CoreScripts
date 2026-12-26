local ServerTriggeredModals = script:FindFirstAncestor("ServerTriggeredModals")
local parent = ServerTriggeredModals.Parent

local LocalUserIdStore = require(parent.LocalUserIdStore).LocalUserIdStore
local Logger = require(ServerTriggeredModals.Logger)
local reportPromptImpression = require(ServerTriggeredModals.reportPromptImpression)
local sendModalImpressionEvent = require(parent.ServerTriggeredModalImpressions).sendModalImpressionEvent

local function handlePromptsResponse(p)
	if type(p) ~= "table" or type(p.custom_prompts) ~= "table" then
		return
	end

	local currentUserId = LocalUserIdStore.getCurrentUserId(false)
	if currentUserId == "" then
		return
	end

	local custom_prompts = p.custom_prompts
	if custom_prompts.SplitPaneEducationalTour == nil then
		return
	end

	local splitPaneEducationalTourStore = require(parent.SplitPane).getSplitPaneEducationalTourStore(false)
	if splitPaneEducationalTourStore.hasHandledCustomPromptForUser(currentUserId) then
		return
	end

	splitPaneEducationalTourStore.setHasHandledCustomPromptForUser(currentUserId, true)
	splitPaneEducationalTourStore.setPendingUserId(currentUserId)
	splitPaneEducationalTourStore.setOnTourVisible(function()
		reportPromptImpression("SplitPaneEducationalTour", "SplitPaneEducationalTour"):catch(function()
			Logger:warning("Failed to report split-pane educational prompt impression")
		end)
		sendModalImpressionEvent("SplitPaneEducationalTour", "SplitPaneEducationalTour")
	end)
	splitPaneEducationalTourStore.setIsOpen(true)
end

return { handlePromptsResponse = handlePromptsResponse }