local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")
local parent = AvatarExperienceCatalog.Parent

local React = require(parent.React)
local useSignalState = require(parent.SignalsReact).useSignalState
local AvatarExperienceCommon = require(parent.AvatarExperienceCommon)
local AvatarExperienceNavigation = require(parent.AvatarExperienceNavigation)

local getTimeoutStatusStore = AvatarExperienceCommon.Stores.getTimeoutStatusStore
local showAvatarChangeFeatureRestriction = AvatarExperienceCommon.Utils.showAvatarChangeFeatureRestriction
local AvatarScreen = AvatarExperienceNavigation.Enums.AvatarScreen

local FFlagAXUseUFRForTimeoutPromptInApp = require(parent.AvatarExperienceFlags).FFlagAXUseUFRForTimeoutPromptInApp

local function useCatalogPageTimeoutPrompt(current, callback)
	local timeoutStatusStore = getTimeoutStatusStore()
	local signalState = useSignalState(timeoutStatusStore.getStatus)
	local signalState2 = useSignalState(timeoutStatusStore.getIsTimedOut)
	local ref = React.useRef(false)
	local ref2 = React.useRef(false)
	local ref3 = React.useRef(current)
	ref3.current = current

	React.useEffect(function()
		if not ref2.current then
			ref2.current = true
			timeoutStatusStore.fetchStatus()
		end
	end, {})

	React.useEffect(function()
		if signalState and not ref.current and ref2.current and signalState.details then
			ref.current = true
			if FFlagAXUseUFRForTimeoutPromptInApp then
				showAvatarChangeFeatureRestriction()
				return
			end
			ref3.current.navigate(AvatarScreen.TimeoutStatusPrompt)
		end
	end, { signalState })

	React.useEffect(function()
		if callback and signalState2 then
			callback()
		end
	end, { signalState2, callback })
end

return useCatalogPageTimeoutPrompt