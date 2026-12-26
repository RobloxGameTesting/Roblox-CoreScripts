local parent = script.Parent
local parent2 = parent.Parent

local AvatarCreationService = game:GetService("AvatarCreationService")

local FocusNavigationUtils = require(parent2.FocusNavigationUtils)
local ReactUtils = require(parent2.ReactUtils)
local React = require(parent2.React)

local SelfieConsentPrompt = require(parent.SelfieConsentPrompt)

local FocusRoot = FocusNavigationUtils.FocusRoot
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum

local useEventConnection = ReactUtils.useEventConnection

local function fn(p)
	local callback = React.useCallback(function()
		p.displaySelfieConsent(true)
	end)
	useEventConnection(AvatarCreationService.OpenSelfieConsent, callback)
	return React.createElement(React.Fragment, {}, {})
end

local function SelfieConsentConnection(_)
	local state, displaySelfieConsent = React.useState(false)

	local prompt
	if state then
		prompt = React.createElement(SelfieConsentPrompt, {
			displaySelfieConsent = displaySelfieConsent,
		})
	end

	return React.createElement(React.Fragment, {}, {
		EventListener = React.createElement(fn, { displaySelfieConsent = displaySelfieConsent }),
		FocusNavigationCoreScriptsWrapper = if prompt ~= nil
			then React.createElement(FocusRoot, {
				surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.CentralOverlay,
				isIsolated = true,
				isAutoFocusRoot = true,
			}, { Prompt = prompt })
			else nil,
	})
end

return SelfieConsentConnection