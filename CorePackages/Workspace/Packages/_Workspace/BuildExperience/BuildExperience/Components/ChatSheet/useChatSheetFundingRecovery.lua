local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)
local useChatSessionCore = require(BuildExperience.Chat.useChatSessionCore)
local ModelPickerTypes = require(BuildExperience.Components.ModelPicker.ModelPickerTypes)
local useCreatorCreditChatUpsellViewModel = require(BuildExperience.Components.BuildChatPage.useCreatorCreditChatUpsellViewModel)
local BuildPillMenuPageHost = require(BuildExperience.Components.BuildPillMenu.BuildPillMenuPageHost)
local FFlagBuildExperienceAdsAndRobuxTelemetry = require(BuildExperience.Flags.FFlagBuildExperienceAdsAndRobuxTelemetry)

local function useChatSheetFundingRecovery(
	data,
	p,
	universeId: number?,
	placeId: number?,
	sessionId: string?,
	flag: boolean?
)
	local state, setState = React.useState(false)
	local callback = React.useCallback(function()
		local current = data.textBoxRef.current
		if current ~= nil then
			current.releaseFocus()
		end
		setState(true)
	end, { data.textBoxRef })
	local onClose = React.useCallback(function()
		setState(false)
	end, {})
	React.useEffect(function()
		setState(false)
	end, { universeId, sessionId })
	local currentSessionId = data.currentSessionId or sessionId

	local isSurfaceVisible = data.answerForm == nil and (not state or universeId == nil) and flag

	local telemetry = if FFlagBuildExperienceAdsAndRobuxTelemetry
		then React.useMemo(function()
			return {
				context = "chat_sheet_card",
				granularity = { universeId = universeId, placeId = placeId, conversationId = currentSessionId },
				isSurfaceVisible = isSurfaceVisible,
			}
		end, { universeId, placeId, currentSessionId, isSurfaceVisible })
		else nil

	local fundingFailure = data.fundingFailure
	local card = useCreatorCreditChatUpsellViewModel({
		namedTier = p
			and p.selectedId == "advanced"
			and (not p.internalTesting or not p.internalTesting.isSelected)
			and "advanced"
			or "default",

		isAssistantResponding = data.isAssistantResponding,
		outOfCreditsPromptFailureCount = if fundingFailure then fundingFailure.count else nil,
		outOfCreditsPromptFailureReason = if fundingFailure then fundingFailure.reason else nil,
		onOpenCreatorCreditPage = if universeId ~= nil then callback else nil,
		telemetry = telemetry,
	})

	local page

	if state and universeId ~= nil then
		page = {
			activePage = {
				type = "creator-credit",
				entryContext = FFlagBuildExperienceAdsAndRobuxTelemetry and "chat_sheet_card" or nil,
			},
			target = { universeId = universeId, placeId = placeId, sessionId = sessionId, isNewGameTarget = false },
			onClose = onClose,
		}
	else
		page = nil
	end

	local v = {
		card = card,
		page = page,
	}
	return v
end

return useChatSheetFundingRecovery