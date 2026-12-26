local Package = script.Parent.Parent
local API_URL = require(Package.API_URL)
local networkRequestsTypes = require(Package.Types.networkRequestsTypes)

game:DefineFastString("ContactImporterUploadUrl", "contacts")
local contactImporterUploadUrl = game:GetFastString("ContactImporterUploadUrl")

return function(p)
	local roduxNetworking = p.roduxNetworking

	return roduxNetworking.POST(
		{ Name = "UploadContactsByUser" },
		function(callback, p)
			return callback(API_URL):path("contacts-api"):path("v1"):path(contactImporterUploadUrl):body({
				countryCode = p.countryCode,
				contacts = p.contacts,
			})
		end
	)
end