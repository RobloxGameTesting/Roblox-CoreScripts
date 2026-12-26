local parent = script.Parent.Parent.Parent
local Rodux = require(parent.Rodux)

local actionCreator = Rodux.makeActionCreator("FIND_CONTACT_FRIENDS_SUCCEEDED_ACTION", function()
	return {
		responseBody = {
			userContactIds = {
				"abc-123-456-1235",
				"bglk-124f-323fd-2443f",
				"fgk49rf-45f0-fsdf45-fd341",
				"gfg4-f1sd-fdfet5-34sddhu",
			},
		},
	}
end)

local actionCreator2 = Rodux.makeActionCreator("GET_CONTACT_ENTITIES", function()
	return {
		responseBody = {
			userContactsEntities = {
				{
					id = "abc-123-456-1235",
					name = "Boberson Bob",
					mutualContacts = false,
				},
				{
					id = "bglk-124f-323fd-2443f",
					name = "Smith John",
					mutualContacts = false,
				},
				{
					id = "fgk49rf-45f0-fsdf45-fd341",
					name = "Robertson Robert",
					mutualContacts = false,
				},
				{ id = "gfg4-f1sd-fdfet5-34sddhu", name = "Folds Ben", mutualContacts = false },
			},
		},
	}
end)

local actionCreator3 = Rodux.makeActionCreator("UPLOAD_CONTACTS", function(matchedContactFields)
	return {
		responseBody = if matchedContactFields
			then { matchedContactFields = matchedContactFields }
			else {
				matchedContactFields = {
					{
						userContactId = "abc-123-456-1235",
						idAssignedByFE = "Boberson Bob1",
					},
					{
						userContactId = "abc-456-1235",
						idAssignedByFE = "Danderson Dan1",
					},
					{
						userContactId = "abc-123-456",
						idAssignedByFE = "Goferson Goff2",
					},
					{ userContactId = "abc-1235", idAssignedByFE = "Toferson Toff1" },
				},
			},
	}
end)

return {
	mockFindContactFriends = "FIND_CONTACT_FRIENDS_SUCCEEDED_ACTION",
	mockFindContactFriendsAction = actionCreator,
	mockGetContactEntitiesByContactId = "GET_CONTACT_ENTITIES",
	mockGetContactEntitiesByContactIdAction = actionCreator2,
	mockUploadContacts = "UPLOAD_CONTACTS",
	mockUploadContactsAction = actionCreator3,
}