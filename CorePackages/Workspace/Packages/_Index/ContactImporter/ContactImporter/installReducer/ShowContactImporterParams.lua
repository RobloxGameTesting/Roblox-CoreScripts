local Package = script.Parent.Parent
local dependencies = require(Package.dependencies)

local SetContactImporterDisplayLogic = require(Package.Actions.SetContactImporterDisplayLogic)
local updateContactImporterModalLogic = dependencies.SocialModalsCommon.Actions.UpdateContactImporterModalLogic
local SetIsPhoneVerified = require(Package.Actions.SetIsPhoneVerified)
local updateIsDiscoverabilityUnset = dependencies.SocialModalsCommon.Actions.UpdateIsDiscoverabilityUnset

local Rodux = dependencies.Rodux
local llama = dependencies.llama
local Constants = require(Package.Common.Constants)

local v = {
	[Constants.SHOULD_SHOW_CONTACT_IMPORTER_FEATURE] = false,
	[Constants.SHOULD_SHOW_CONTACT_IMPORTER_UPSELL_MODAL] = false,
	hasOSPermissions = false,
	isPhoneVerified = false,
	isDiscoverabilityUnset = false,
}

return Rodux.createReducer(v, {
	[SetContactImporterDisplayLogic.name] = function(_, data)
		local hasOSPermissions = data.hasOSPermissions
		local isPhoneVerified = data.isPhoneVerified
		local shouldShowContactImporterUpsellAgain = data.shouldShowContactImporterUpsellAgain
		local phoneNumberDiscoverability = data.phoneNumberDiscoverability

		local isUserOptedInLocalStorage = hasOSPermissions and data.isUserOptedInLocalStorage

		return {
			[Constants.SHOULD_SHOW_CONTACT_IMPORTER_FEATURE] = true,

			[Constants.SHOULD_SHOW_CONTACT_IMPORTER_UPSELL_MODAL] = not isUserOptedInLocalStorage
				and shouldShowContactImporterUpsellAgain,

			hasOSPermissions = hasOSPermissions,
			isPhoneVerified = isPhoneVerified,
			isDiscoverabilityUnset = phoneNumberDiscoverability == Constants.DISCOVERABILITY_UNSET,
		}
	end,
	[updateContactImporterModalLogic.name] = function(p, p2)
		local joined = llama.Dictionary.join(p, {
			hasOSPermissions = p2.hasOSPermissions,
			[Constants.SHOULD_SHOW_CONTACT_IMPORTER_UPSELL_MODAL] = p2[Constants.SHOULD_SHOW_CONTACT_IMPORTER_UPSELL_MODAL],
		})

		return joined
	end,
	[SetIsPhoneVerified.name] = function(p, p2)
		return llama.Dictionary.join(p, { isPhoneVerified = p2.isPhoneVerified })
	end,
	[updateIsDiscoverabilityUnset.name] = function(p, p2)
		return llama.Dictionary.join(p, { isDiscoverabilityUnset = p2.isDiscoverabilityUnset })
	end,
})