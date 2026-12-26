local UserList = script:FindFirstAncestor("UserList")
local parent = UserList.Parent

local React = require(parent.React)
local ContactsContext = require(UserList.Context.ContactsContext)
local Types = require(UserList.Common.Types)

local function useContactsData(key: string)
	local contacts = React.useContext(ContactsContext)
	local contact = contacts.contacts[key]

	return React.useMemo(function()
		if contact == nil then
			return nil
		end
		return {
			isLoading = contact.isLoading or false,
			name = contact.name or "",
			avatarThumbnailUrl = contact.avatarThumbnailUrl or "",
		}
	end, { key, contact })
end

return useContactsData