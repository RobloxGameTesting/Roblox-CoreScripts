local ContactImporter = script:FindFirstAncestor("ContactImporter")
local dependencies = require(ContactImporter.dependencies)
local RODUX_KEY = require(ContactImporter.Common.Constants).RODUX_KEY
local RoduxNetworking = dependencies.RoduxNetworking
local NetworkStatus = RoduxNetworking.Enum.NetworkStatus
local NetworkingFriends = dependencies.NetworkingFriends
local NetworkingContacts = dependencies.NetworkingContacts
local RoduxContacts = dependencies.RoduxContacts
local Selectors = RoduxContacts.Selectors
local memoize = dependencies.memoize
local getDeepValue = dependencies.SocialLibraries.Dictionary.getDeepValue

local getDeviceContacts = require(script.Parent.getDeviceContacts)
local decorateMatchedContact = require(script.Parent.decorateMatchedContact)

local function ContactsListMapStateToProps(props)
	local localUserId = props.LocalUserId

	local deepValue = getDeepValue(props, RODUX_KEY .. ".Contacts")
	local deviceContacts = memoize(getDeviceContacts)(deepValue)
	local matchedContacts = decorateMatchedContact(Selectors.sortContacts(props), deepValue)

	local isFetching = true
	if NetworkingFriends.RequestFriendshipFromContactId.getStatus(props, localUserId) ~= NetworkStatus.Fetching then
		isFetching = NetworkingContacts.FindContactFriends.getStatus(props, localUserId) == NetworkStatus.Fetching
			or NetworkingContacts.GetContactEntitiesByContactId.getStatus(props, localUserId) == NetworkStatus.Fetching
			or NetworkingContacts.UploadContactsByUser.getStatus(props, localUserId) == NetworkStatus.Fetching
	end
	return {
		localUserId = props.LocalUserId,
		matchedContacts = matchedContacts,
		deviceContacts = deviceContacts,
		screenSize = props.ScreenSize,
		isFetching = isFetching,
	}
end

return ContactsListMapStateToProps