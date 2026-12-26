local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Cryo = require(parent.Cryo)
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local RoactUtils = require(parent.RoactUtils)
local ProviderContainer = RoactUtils.Components.ProviderContainer

local GroupOSADialog = require(AppChat.Components.OSA.GroupOSADialog)
local GetOverlayStore = require(AppChat.Stores.GetOverlayStore)

local FFlagAppChatShowOSAOnPageEntry = require(parent.SharedFlags).FFlagAppChatShowOSAOnPageEntry

local byOverlayType = { GroupOSADialog = GroupOSADialog }

local function OverlayHost(props)
	local overlayStore = GetOverlayStore(false)
	local signalState = SignalsReact.useSignalState(overlayStore.getCurrentOverlay)

	local signalState2 = SignalsReact.useSignalState(overlayStore.getOverlayDefaultProps)

	local onClose = React.useCallback(function()
		overlayStore.dismissOverlay()
	end, {})

	local overlayType = signalState and signalState.overlayType
	local v = overlayType and byOverlayType[overlayType]
	if not v then
		return nil
	end

	local props2 = Cryo.Dictionary.union(signalState2 or {}, signalState.overlayProps or {})
	if FFlagAppChatShowOSAOnPageEntry then
		local propsOnClose = props2.onClose
		function props2.onClose()
			if propsOnClose then
				propsOnClose()
			end
			onClose()
		end
	else
		props2.onClose = onClose
	end
	props2.hasBackdrop = true
	props2.disablePortal = false

	local overlay = React.createElement(v, props2)

	if props.providers and #props.providers > 0 then
		return React.createElement(ProviderContainer, { providers = props.providers }, { Overlay = overlay })
	end

	return overlay
end

return OverlayHost