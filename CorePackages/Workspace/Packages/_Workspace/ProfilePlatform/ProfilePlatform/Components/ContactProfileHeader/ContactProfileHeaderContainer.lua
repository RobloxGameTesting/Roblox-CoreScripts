local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local React = require(parent.React)

local Enums = require(ProfilePlatform.Common.Enums)
local useProfileJsonComponent = require(ProfilePlatform.Hooks.useProfileJsonComponent)
local ContactProfileHeader = require(ProfilePlatform.Components.ContactProfileHeader.ContactProfileHeader)

local function ContactProfileHeaderContainer(props)
	local profileJsonComponent = useProfileJsonComponent(Enums.Components.ContactProfileHeader)
	local contactName = profileJsonComponent.contactName
	local avatarThumbnailUrl = profileJsonComponent.avatarThumbnailUrl

	return React.createElement(ContactProfileHeader, {
		layoutOrder = props.layoutOrder,
		contactName = contactName,
		avatarThumbnailUrl = avatarThumbnailUrl,
	})
end

return ContactProfileHeaderContainer