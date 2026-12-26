local Package = script.Parent.Parent
local parent = Package.Parent
local dependencies = require(Package.dependencies)

local NetworkingContacts = dependencies.NetworkingContacts
local contactImporterSync = require(Package.Utils.contactImporterSync)
local formatContacts = require(Package.Utils.formatContacts)
local UploadContactsSources = require(Package.Analytics.Enums.UploadContactsSources)
local PermissionsProtocol = require(parent.PermissionsProtocol).PermissionsProtocol

local default = PermissionsProtocol.default
local list = { PermissionsProtocol.Permissions.CONTACTS_ACCESS }

return function(p: string, object, p2, flag: boolean?)
	return function(object2)
		default:hasPermissions(list)
			:andThen(function(p3)
				local v = p3 and p3.status == PermissionsProtocol.Status.AUTHORIZED
				if v then
					local unixTimestampMillis = DateTime.now().UnixTimestampMillis

					local shouldSyncContacts = contactImporterSync:shouldSyncContacts(p2, p, unixTimestampMillis)
					if flag or shouldSyncContacts then
						return object:getContacts()
							:andThen(function(p)
								local formattedContacts = formatContacts(p)
								formattedContacts.source = UploadContactsSources.AutoSync
								return object2:dispatch(NetworkingContacts.UploadContactsByUser.API(formattedContacts))
							end)
							:andThen(function()
								return contactImporterSync:updateSyncTimestamp(p2, p, unixTimestampMillis)
							end)
							:catch(function() end)
					end
				end
			end)
			:catch(function() end)
	end
end