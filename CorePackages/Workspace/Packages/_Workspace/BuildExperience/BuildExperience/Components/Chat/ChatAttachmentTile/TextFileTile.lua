local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)

local AttachmentIcon = require(script.Parent.AttachmentIcon)
local ChatAttachmentTile = require(script.Parent.ChatAttachmentTile)
local IconTextTileContent = require(script.Parent.IconTextTileContent)
local TileAspectRatio = require(script.Parent.TileAspectRatio)
local truncateWithEllipsis = require(script.Parent.truncateWithEllipsis)

local function splitFileName(fileName: string) -- 1 equivalent call inferred from this helper
	local result = truncateWithEllipsis(fileName, 20)
	local match, match2 = string.match(fileName, "^(.+)%.([^.]+)$")
	if result ~= fileName and match and match2 and #match2 <= 6 then
		return truncateWithEllipsis(match, 12), `.{match2}`
	end
	return result, nil
end

local function TextFileTile(props)
	local testId = props.testId or "TextFileTile"
	local text, suffix = splitFileName(props.fileName) -- inferred equivalent call

	return React.createElement(ChatAttachmentTile, {
		aspectRatio = TileAspectRatio.Square,
		isMedia = false,
		tile = props,
		testId = testId,
	}, {
		Content = React.createElement(IconTextTileContent, {
			iconName = AttachmentIcon.TextFile,
			text = text,
			suffix = suffix,
			testId = `{testId}.Content`,
		}),
	})
end

return TextFileTile