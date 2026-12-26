local Package = script.Parent.Parent
local dependencies = require(Package.dependencies)
local NetworkingUserSettings = dependencies.NetworkingUserSettings
local NetworkingAccountInformation = dependencies.NetworkingAccountInformation
local PermissionsProtocol = dependencies.PermissionsProtocol
local Promise = dependencies.Promise
local llama = dependencies.llama
local contactImporterModalInfo = require(Package.Utils.contactImporterModalInfo)
local updateOptedInUsers = dependencies.SocialModalsCommon.Utils.updateOptedInUsers
local contactImporterOSPermissions = require(Package.Utils.contactImporterOSPermissions)
local Constants = require(Package.Common.Constants)
local SetContactImporterDisplayLogic = require(Package.Actions.SetContactImporterDisplayLogic)

local function fn(_) end

return function(p: string, object, p2)
	return function(object2)
		local promises = {
			object2:dispatch(NetworkingUserSettings.GetUserSettings.API({})):andThen(function(p)
				return Promise.resolve({
					phoneNumberDiscoverability = p.responseBody.phoneNumberDiscoverability,
				}, fn)
			end),
			object2:dispatch(NetworkingAccountInformation.GetPhoneInformation.API()):andThen(function(p)
				return Promise.resolve({ isPhoneVerified = p.responseBody.isVerified }, fn)
			end),
			object:hasPermissions({ PermissionsProtocol.Permissions.CONTACTS_ACCESS }):andThen(function(p)
				local hasOSPermissions = p and p.status == PermissionsProtocol.Status.AUTHORIZED
				if not hasOSPermissions then
					updateOptedInUsers:clearLocalStorage(p2)
				end
				return Promise.resolve({ hasOSPermissions = hasOSPermissions })
			end, fn),
		}
		Promise.all(promises)
			:andThen(function(items)
				local v = {}
				for _, item in items do
					v = llama.Dictionary.join(v, item)
				end

				local userOptedInLocalStorage = contactImporterModalInfo:isUserOptedInLocalStorage(p2, p)

				local shouldUserSeeModalPotentiallyAgain = contactImporterModalInfo:shouldUserSeeModalPotentiallyAgain(
					p2,
					p
				)
				v[Constants.SHOULD_SHOW_CONTACT_IMPORTER_UPSELL_AGAIN] = shouldUserSeeModalPotentiallyAgain

				v[Constants.IS_USER_OPTED_IN_LOCAL_STORAGE] = userOptedInLocalStorage
				object2:dispatch(SetContactImporterDisplayLogic(v))

				local lastOSPermissionSettings = contactImporterOSPermissions:getLastOSPermissionSettings(p2)
				local hasOSPermissions = v.hasOSPermissions
				if lastOSPermissionSettings == hasOSPermissions then
				end

				contactImporterOSPermissions:updateOSPermissionSettings(p2, hasOSPermissions)
			end)
			:catch(function() end)
	end
end