local parent = script.Parent.Parent
local dependencies = require(parent.dependencies)
local updateOptedInUsers = dependencies.SocialModalsCommon.Utils.updateOptedInUsers
local PermissionsProtocol = dependencies.PermissionsProtocol
local AppStorageService = dependencies.AppStorageService

return function(object, callback)
	object:hasPermissions({ PermissionsProtocol.Permissions.CONTACTS_ACCESS }):andThen(function(p)
		local v = p and p.status == PermissionsProtocol.Status.AUTHORIZED

		if not v then
			updateOptedInUsers:clearLocalStorage(AppStorageService)
		end
		if callback then
			callback(v)
		end
	end)
		:catch(function(_)
			if callback then
				callback(false)
			end
		end)
end