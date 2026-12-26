local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)

local AttachmentIcon = require(script.Parent.AttachmentIcon)
local ChatAttachmentTile = require(script.Parent.ChatAttachmentTile)
local chatTypes = require(BuildExperience.Chat.chatTypes)
local IconTextTileContent = require(script.Parent.IconTextTileContent)
local TileAspectRatio = require(script.Parent.TileAspectRatio)

local function ResourceTile(props)
	local testId = props.testId or "ResourceTile"
	local attachment = props.attachment

	return React.createElement(ChatAttachmentTile, {
		aspectRatio = TileAspectRatio.Square,
		isMedia = false,
		tile = props,
		testId = testId,
	}, {
		Content = React.createElement(IconTextTileContent, {
			iconName = AttachmentIcon.fromResourceAttachment(attachment),
			text = if attachment.type == "resource_link" then attachment.name else attachment.resource.uri,
			testId = `{testId}.Content`,
		}),
	})
end

return ResourceTile