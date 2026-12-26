local Package = script.Parent.Parent.Parent.Parent
local parent = Package.Parent

local dependencies = require(Package.dependencies)
local LocalTypes = require(Package.Common.LocalTypes)
local NetworkingContacts = dependencies.NetworkingContacts
local RoduxContacts = dependencies.RoduxContacts
local Promise = dependencies.Promise
local llama = dependencies.llama
local friendsStoreChallengeNetwork = require(Package.Networking.friendsStoreChallengeNetwork)
local friendsStore = require(parent.DataHydration).Friends.FriendsStore.get()

local function ContactsListMapDispatchToProps(callback)
	return {
		requestFriendship = function(p)
			return friendsStore.RequestFriendship(
				p.contactId,
				nil,
				{ isContact = true },
				friendsStoreChallengeNetwork
			)
		end,
		findContacts = function()
			return callback(NetworkingContacts.FindContactFriends.API()):andThen(function(p)
				return p.responseBody.userContactIds
			end)
		end,
		getContactEntities = function(p)
			if llama.isEmpty(p) or not p then
				return Promise.resolve()
			end
			return callback(NetworkingContacts.GetContactEntitiesByContactId.API(p))
		end,

		uploadContacts = function(p)
			return callback(NetworkingContacts.UploadContactsByUser.API(p))
		end,
		deviceContactsReceived = function(p)
			return callback(RoduxContacts.Actions.DeviceContactsReceived(p))
		end,
		requestSent = function(id)
			return callback(RoduxContacts.Actions.RequestSent({ id = id }))
		end,
	}
end

return ContactsListMapDispatchToProps