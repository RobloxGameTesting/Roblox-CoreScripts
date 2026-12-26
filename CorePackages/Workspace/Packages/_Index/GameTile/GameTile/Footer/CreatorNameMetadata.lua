local GameTile = script:FindFirstAncestor("GameTile")

local parent = GameTile.Parent
local GridTileTextFooter = require(GameTile.Footer.GridTileTextFooter)
local React = require(parent.React)
local useLocalization = require(parent.Localization).Hooks.useLocalization

local result = utf8.char(57344)

local function CreatorNameMetadata(props)
	local localization = useLocalization({ creatorByLabel = "Feature.GameDetails.Label.By" })
	local creatorByLabel = localization.creatorByLabel

	local text = React.useMemo(function(): string
		if props.name == nil or props.name == "" then
			return ""
		end
		return `<b>{creatorByLabel} {props.name}</b>{if props.hasVerifiedBadge then result else ""}`
	end, { creatorByLabel, props.name, props.hasVerifiedBadge })

	return React.createElement(GridTileTextFooter, {
		LayoutOrder = props.LayoutOrder,
		AnchorPoint = props.AnchorPoint,
		Position = props.Position,
		RichText = true,
		text = text,
		useLargerFont = true,
		isUnifiedGameTile = true,
	})
end

return CreatorNameMetadata