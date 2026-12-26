local AvatarCreationService = game:GetService("AvatarCreationService")

local SelfieQr = script:FindFirstAncestor("SelfieQr")
local parent = SelfieQr.Parent

local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local React = require(parent.React)
local ReactUtils = require(parent.ReactUtils)
local SelfieQRCode = require(SelfieQr.SelfieQRCode)

local FocusRoot = FocusNavigationUtils.FocusRoot
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum

local useEventConnection = ReactUtils.useEventConnection

local function fn(p)
	local callback = React.useCallback(function(url, jobId)
		p.displaySelfieQRCode(true)
		p.jobData.url = url
		p.jobData.jobId = jobId
	end)
	useEventConnection(AvatarCreationService.OpenSelfieQRCode, callback)
	return React.createElement(React.Fragment, {}, {})
end

local function SelfieQRConnection(_)
	local state, displaySelfieQRCode = React.useState(false)
	local current = React.useRef({ url = "", jobId = "" }).current

	local dialog
	if state then
		dialog = React.createElement(SelfieQRCode, {
			displaySelfieQRCode = displaySelfieQRCode,
			url = current.url,
			jobId = current.jobId,
		})
	end

	return React.createElement(React.Fragment, {}, {
		EventListener = React.createElement(fn, {
			displaySelfieQRCode = displaySelfieQRCode,
			jobData = current,
		}),
		FocusNavigationCoreScriptsWrapper = if dialog ~= nil
			then React.createElement(FocusRoot, {
				surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.CentralOverlay,
				isIsolated = true,
				isAutoFocusRoot = true,
			}, { Dialog = dialog })
			else nil,
	})
end

return SelfieQRConnection