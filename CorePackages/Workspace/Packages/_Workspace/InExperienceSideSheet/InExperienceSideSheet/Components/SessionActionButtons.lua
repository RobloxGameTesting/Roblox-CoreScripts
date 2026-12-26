local InExperienceSideSheet = script:FindFirstAncestor("InExperienceSideSheet")
local parent = InExperienceSideSheet.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local Foundation = require(parent.Foundation)
local View = Foundation.View

local SharedFlags = require(parent.SharedFlags)
local FFlagEnableWhatsNew = SharedFlags.FFlagEnableWhatsNew
local FFlagShowSwitchServerButton = SharedFlags.FFlagShowSwitchServerButton
local isPioneerLaunch = require(parent.PioneerUtils).isPioneerLaunch

local whatsNewAnchor = if FFlagEnableWhatsNew then require(parent.WhatsNew).WhatsNewAnchor else nil

local GetSessionActionButtonsStore = require(InExperienceSideSheet.Stores.GetSessionActionButtonsStore)
local FFlagPioneerSwitchServerNextToRespawn = require(InExperienceSideSheet.Flags).FFlagPioneerSwitchServerNextToRespawn
local Types = require(InExperienceSideSheet.Common.Types)

local buildSessionActionButtonLayout = require(InExperienceSideSheet.Utils.buildSessionActionButtonLayout)

local function getSessionActionButtonConfigs(p)
	local sessionActionButtonConfigs = GetSessionActionButtonsStore(p).sessionActionButtonConfigs
	if FFlagShowSwitchServerButton or isPioneerLaunch() and FFlagPioneerSwitchServerNextToRespawn then
		local sessionActionButtonConfigs2 = {}
		for _, sessionActionButtonConfig in sessionActionButtonConfigs do
			if sessionActionButtonConfig.getIsHidden == nil or not sessionActionButtonConfig.getIsHidden(p) then
				table.insert(sessionActionButtonConfigs2, sessionActionButtonConfig)
			end
		end
		return sessionActionButtonConfigs2
	end

	return sessionActionButtonConfigs
end

local function SessionActionButtons(props)
	local signalState = SignalsReact.useSignalState(getSessionActionButtonConfigs)

	local list = signalState
	if not FFlagShowSwitchServerButton and isPioneerLaunch() and not FFlagPioneerSwitchServerNextToRespawn then
		list = {}
		for _, state in signalState do
			if state.getIsHidden == nil or not state.getIsHidden() then
				table.insert(list, state)
			end
		end
	end

	local sessionActionButtonLayout = buildSessionActionButtonLayout(list)

	local sessionActions = React.createElement(View, {
		tag = "col gap-small size-full-0 auto-y",
		LayoutOrder = props.layoutOrder,
	}, sessionActionButtonLayout)

	if FFlagEnableWhatsNew then
		return React.createElement(whatsNewAnchor, {
			anchorId = "LeaveRespawn",
			LayoutOrder = props.layoutOrder,
		}, { SessionActions = sessionActions })
	end

	return sessionActions
end

return React.memo(SessionActionButtons)