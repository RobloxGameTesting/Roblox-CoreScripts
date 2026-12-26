local Package = script.Parent.Parent
local API_URL = require(Package.API_URL)
local networkRequestsTypes = require(Package.Types.networkRequestsTypes)

game:DefineFastString("ContactImporterFindFriendsUrl", "contacts")
local contactImporterFindFriendsUrl = game:GetFastString("ContactImporterFindFriendsUrl")

return function(p)
	local roduxNetworking = p.roduxNetworking

	return roduxNetworking.GET({ Name = "FindContactFriends" }, function(callback)
		return callback(API_URL):path("contacts-api"):path("v1"):path(contactImporterFindFriendsUrl)
	end)
end