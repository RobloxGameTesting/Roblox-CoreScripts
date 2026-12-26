local parent = script.Parent
local parent2 = parent.Parent

local HttpService = game:GetService("HttpService")

local CoreScriptsRootProvider = require(parent2.CoreScriptsRoactCommon).CoreScriptsRootProvider
local React = require(parent2.React)
local RoactCompat = require(parent2.RoactCompat)
local RoactNetworking = require(parent2.RoactServiceTags).RoactNetworking
local RoactServices = require(parent2.RoactServices).RoactServices

local SelfieConsentConnection = require(parent.SelfieConsentConnection)

local requestInternalWrapper = require(parent2.Http).NetworkLayers.requestInternalWrapper

local SelfieConsentDialog = {}

local function fn(target, children)
	local children2 = React.createElement(CoreScriptsRootProvider, {}, {
		RoactServicesProvider = React.createElement(RoactServices.ServiceProvider, {
			services = {
				[RoactNetworking] = requestInternalWrapper(HttpService),
			},
		}, children),
	})
	children2 = React.createElement("Folder", nil, children2)
	return RoactCompat.mount(children2, target, "SelfieConsentRoot")
end

function SelfieConsentDialog.createDialog()
	local dialog = {}

	function dialog.mountCoreUI(p)
		dialog._coreUiHandle = fn(p, {
			SelfieConsent = React.createElement(SelfieConsentConnection, {}),
		})
	end
	return dialog
end

return SelfieConsentDialog