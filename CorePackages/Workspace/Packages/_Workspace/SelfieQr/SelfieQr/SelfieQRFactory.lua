local HttpService = game:GetService("HttpService")

local SelfieQr = script:FindFirstAncestor("SelfieQr")
local parent = SelfieQr.Parent

local CoreScriptsRootProvider = require(parent.CoreScriptsRoactCommon).CoreScriptsRootProvider
local React = require(parent.React)
local Roact = require(parent.Roact)
local RoactNetworking = require(parent.RoactServiceTags).RoactNetworking
local RoactServices = require(parent.RoactServices).RoactServices
local SelfieQRConnection = require(SelfieQr.SelfieQRConnection)

local requestInternalWrapper = require(parent.Http).NetworkLayers.requestInternalWrapper

local SelfieQRFactory = {}
local done = false

local function fn(target, children)
	local children2 = React.createElement(CoreScriptsRootProvider, {}, {
		RoactServicesProvider = React.createElement(RoactServices.ServiceProvider, {
			services = {
				[RoactNetworking] = requestInternalWrapper(HttpService),
			},
		}, children),
	})

	children2 = React.createElement("Folder", nil, children2)

	return Roact.mount(children2, target, "SelfieQRRoot")
end

function SelfieQRFactory.createFactory()
	local factory = {}
	function factory.mountCoreUI(p)
		if done then
			return
		end

		done = true

		factory._coreUiHandle = fn(p, {
			SelfieQR = React.createElement(SelfieQRConnection, {}),
		})
	end
	return factory
end

return SelfieQRFactory