local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)

local AttachmentIcon = require(script.Parent.AttachmentIcon)
local ChatAttachmentTile = require(script.Parent.ChatAttachmentTile)
local IconTextTileContent = require(script.Parent.IconTextTileContent)
local TileAspectRatio = require(script.Parent.TileAspectRatio)
local collapseWhitespace = require(script.Parent.collapseWhitespace)
local truncateWithEllipsis = require(script.Parent.truncateWithEllipsis)

local function PastedTextTile(props)
	local testId = props.testId or "PastedTextTile"

	return React.createElement(ChatAttachmentTile, {
		aspectRatio = TileAspectRatio.Landscape,
		isMedia = false,
		tile = props,
		testId = testId,
	}, {
		Content = React.createElement(IconTextTileContent, {
			iconName = AttachmentIcon.PastedText,
			text = truncateWithEllipsis(collapseWhitespace(props.text), 27),
			testId = `{testId}.Content`,
		}),
	})
end

return PastedTextTile