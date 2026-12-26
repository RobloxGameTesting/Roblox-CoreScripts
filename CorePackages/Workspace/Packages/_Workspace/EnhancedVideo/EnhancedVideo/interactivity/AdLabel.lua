local parent = script.Parent
local parent2 = parent.Parent.Parent
local React = require(parent2.React)
local AdLabel = require(parent2.AdLabel).AdLabel

local EnhancedVideoStore = require(parent.Parent.EnhancedVideoStore)
local useSignalState = require(parent2.SignalsReact).useSignalState

local function AdLabelContainer(props)
	local enhancedVideoStore = EnhancedVideoStore(false)
	local adDisclosureText = useSignalState(enhancedVideoStore.getAdDisclosureText)
	local showAdPreferencesUrl = useSignalState(enhancedVideoStore.getShowAdPreferencesUrl)
	return React.createElement(AdLabel, {
		sendPauseEvent = props.sendPauseEvent,
		adDisclosureText = adDisclosureText,
		showAdPreferencesUrl = showAdPreferencesUrl,
	})
end

return React.memo(AdLabelContainer)