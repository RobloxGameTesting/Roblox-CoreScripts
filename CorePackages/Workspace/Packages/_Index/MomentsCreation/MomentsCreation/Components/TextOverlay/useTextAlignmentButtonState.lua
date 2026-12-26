local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local BuilderIcons = require(parent.BuilderIcons)
local Dash = require(parent.Dash)
local MomentsCommon = require(parent.MomentsCommon)
local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local useCallback = React.useCallback
local useMemo = React.useMemo
local useSignalState = SignalsReact.useSignalState

local EventNames = MomentsCommon.Analytics.EventNames
local fireAnalyticsEvent = require(MomentsCreation.Analytics.fireAnalyticsEvent)
local makeCreationEventFields = require(MomentsCreation.Analytics.makeCreationEventFields)
local FFlagMomentsTextOverlayV2Redesign = MomentsCommon.Flags.FFlagMomentsTextOverlayV2Redesign

local CreationFlowTypes = require(MomentsCreation.Types.CreationFlowTypes)
local MomentsTypes = require(parent.MomentsTypes)

local list = { Enum.TextXAlignment.Center, Enum.TextXAlignment.Left, Enum.TextXAlignment.Right }

local icons = {
	[Enum.TextXAlignment.Left.Name] = BuilderIcons.Icon.FourBarsHorizontalRightAligned,
	[Enum.TextXAlignment.Center.Name] = BuilderIcons.Icon.FourBarsHorizontalCenterAligned,
	[Enum.TextXAlignment.Right.Name] = BuilderIcons.Icon.FourBarsHorizontalLeftAligned,
}

local function nextAlignment(textXAlignment) -- 1 equivalent call inferred from this helper
	for i, item in list do
		if item == textXAlignment then
			return list[i % #list + 1]
		end
	end
	return Enum.TextXAlignment.Center
end

local function useTextAlignmentButtonState(p)
	local computed = useMemo(function()
		return Signals.createComputed(function(p2)
			local activeSession = p.getActiveSession(p2)
			local draft = if activeSession ~= nil then activeSession.getDraft(p2) else nil
			local v = draft and draft[1]
			return if v ~= nil then v.textOverlayStyle.textXAlignment else Enum.TextXAlignment.Center
		end)
	end, { p })
	local signalState = useSignalState(computed)

	local onActivated = useCallback(function()
		local activeSession = p.getActiveSession(false)
		if activeSession == nil then
			return
		end
		local draft = activeSession.getDraft(false)
		local v = draft and draft[1]
		if v == nil then
			return
		end
		local textXAlignment = nextAlignment(v.textOverlayStyle.textXAlignment) -- inferred equivalent call
		activeSession.update({ Dash.joinDeep(v, { textOverlayStyle = { textXAlignment = textXAlignment } }) })

		if FFlagMomentsTextOverlayV2Redesign then
			fireAnalyticsEvent(
				EventNames.EditingFlowTextOverlayAlignmentSelected,
				makeCreationEventFields.makeTextOverlayEventFields({ alignment = textXAlignment.Name })
			)
		end
	end, { p })

	return {
		icon = icons[signalState.Name] or BuilderIcons.Icon.FourBarsHorizontalCenterAligned,
		onActivated = onActivated,
	}
end

return useTextAlignmentButtonState