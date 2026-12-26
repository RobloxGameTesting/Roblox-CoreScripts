local Package = script.Parent.Parent
local Players = game:GetService("Players")

local ErrorOccurred = require(Package.Actions.ErrorOccurred)
local SetPromptState = require(Package.Actions.SetPromptState)
local UpsellFlow = require(Package.Enums.UpsellFlow)
local PromptState = require(Package.Enums.PromptState)
local PurchaseError = require(Package.Enums.PurchaseError)
local hideWindow = require(Package.Thunks.hideWindow)
local getUpsellFlow = require(Package.NativeUpsell.getUpsellFlow)
local Analytics = require(Package.Services.Analytics)
local ExternalSettings = require(Package.Services.ExternalSettings)
local Network = require(Package.Services.Network)
local PlatformInterface = require(Package.Services.PlatformInterface)
local Thunk = require(Package.Thunk)
local Promise = require(Package.Promise)

local list = {
	Analytics,
	ExternalSettings,
	Network,
	PlatformInterface,
}

local function openSecuritySettings(p: string?)
	return Thunk.new(script.Name, list, function(object, analytics)
		local analytics2 = analytics[Analytics]
		local externalSettings = analytics[ExternalSettings]
		local platformInterface = analytics[PlatformInterface]
		local state = object:getState()

		local upsellFlow = getUpsellFlow(externalSettings.getPlatform())

		if upsellFlow == UpsellFlow.Web then
			local productId = state.productInfo.productId
			local requestType = state.requestType

			analytics2.signalTwoSVSettingsErrorConfirmed(productId, requestType)
			if p then
				platformInterface.openSecuritySettings(p)
			else
				platformInterface.openSecuritySettings()
			end
		end
		object:dispatch(hideWindow())
	end)
end

return openSecuritySettings