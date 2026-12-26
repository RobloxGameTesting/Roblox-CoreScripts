local parent = script.Parent
local parent2 = parent.Parent

local HttpService = game:GetService("HttpService")

local React = require(parent2.React)
local RoactCompat = require(parent2.RoactCompat)
local RoactNetworking = require(parent2.RoactServiceTags).RoactNetworking
local RoactServices = require(parent2.RoactServices).RoactServices
local requestInternalWrapper = require(parent2.Http).NetworkLayers.requestInternalWrapper

local CoreScriptsRootProvider = require(parent2.CoreScriptsRoactCommon).CoreScriptsRootProvider

local EventInExperiencePrompts = require(parent.Components.CoreUI.EventInExperiencePrompts)

local EventsInExperienceApp = {}

local function fn(target, children)
	local children2 = React.createElement(CoreScriptsRootProvider, {}, {
		RoactServicesProvider = React.createElement(RoactServices.ServiceProvider, {
			services = {
				[RoactNetworking] = requestInternalWrapper(HttpService),
			},
		}, children),
	})
	children2 = React.createElement("Folder", nil, children2)
	return RoactCompat.mount(children2, target, "EventsInExperienceRoot")
end

function EventsInExperienceApp.createApp()
	local app = { _coreUiHandle = nil }

	function app.mountCoreUI(p)
		app._coreUiHandle = fn(p, {
			EventInExperiencePrompts = React.createElement(EventInExperiencePrompts),
		})
	end

	function app.unMountCoreUI()
		if app._coreUiHandle then
			RoactCompat.unmount(app._coreUiHandle)
			app._coreUiHandle = nil
		end
	end

	return app
end

return EventsInExperienceApp