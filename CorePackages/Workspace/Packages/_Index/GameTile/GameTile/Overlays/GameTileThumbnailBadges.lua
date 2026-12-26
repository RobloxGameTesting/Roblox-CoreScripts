local GameTile = script:FindFirstAncestor("GameTile")

local parent = GameTile.Parent
local flaggedMutedError = require(parent.Loggers).flaggedMutedError
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local React = require(parent.React)

local GameTileConstants = require(GameTile.GameTileConstants)
local GameTileOverlayBadge = require(GameTile.Overlays.GameTileOverlayBadge)
local GameTileTypes = require(GameTile.GameTileTypes)
local TileBadgeIconNamesByType = GameTileConstants.TileBadgeIconNamesByType
local TileBadgeComponentTypeValues = GameTileConstants.TileBadgeComponentTypeValues

local function getBadgeStyleOptions(tokens, tileBadgeComponentType)
	local dict = {
		[TileBadgeComponentTypeValues.Pill] = {
			backgroundColorStyle = tokens.Color.Extended.White.White_90,
			contentColorStyle = tokens.LightMode.Content.Emphasis,
			cornerRadius = UDim.new(1, 0),
			verticalPadding = tokens.Size.Size_150,
		},
		[TileBadgeComponentTypeValues.RoundedRectangle] = {
			backgroundColorStyle = tokens.Color.Extended.Black.Black_90,
			contentColorStyle = tokens.DarkMode.Content.Emphasis,
			cornerRadius = UDim.new(0.2, 0),
			verticalPadding = tokens.Size.Size_100,
		},
	}

	local badgeStyleOptions = tileBadgeComponentType and dict[tileBadgeComponentType]

	if tileBadgeComponentType ~= nil and not badgeStyleOptions then
		flaggedMutedError(
			"GameTileOverlayBadgeInvalidComponentTypeError",
			`Unsupported game tile badge component type: {tileBadgeComponentType}`
		)
	end

	return badgeStyleOptions or dict[TileBadgeComponentTypeValues.Pill]
end

local function GameTileThumbnailBadges(props)
	local tokens = useTokens()
	local padding = props.padding or tokens.Padding.Medium

	local maxWidthBinding, setMaxWidthBinding = React.useBinding(0)

	local callback = React.useCallback(function(guiObject)
		local x = guiObject.AbsoluteSize.X
		setMaxWidthBinding(x - padding * 2)
	end, { padding })

	local children = {}

	for k, tileBadge in props.tileBadgesByPosition do
		local position
		local anchorPoint
		local tileBadgePositionCalculator = GameTileConstants.TileBadgePositionCalculators[k]
		if tileBadgePositionCalculator then
			position, anchorPoint = tileBadgePositionCalculator(padding)
		else
			flaggedMutedError(
				"GameTileOverlayBadgeInvalidPositionError",
				`Unsupported game tile badge position: {k}`
			)
		end

		if #tileBadge > 0 then
			local entry = tileBadge[1]

			local icons
			if entry.icons and #entry.icons > 0 then
				icons = {}
				for _, icon in entry.icons do
					local tileBadgeIconName = TileBadgeIconNamesByType[icon]

					if tileBadgeIconName then
						table.insert(icons, tileBadgeIconName)
					else
						warn(`Unsupported game tile badge icon type: {icon}`)
					end
				end
			end

			children[k .. "TileBadge"] = React.createElement(GameTileOverlayBadge, {
				Position = position,
				AnchorPoint = anchorPoint,
				maxWidthBinding = maxWidthBinding,
				icons = icons,
				text = entry.text,
				styleOptions = getBadgeStyleOptions(tokens, entry.tileBadgeComponentType),
			})
		end
	end

	return React.createElement("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 1, 0),
		[React.Change.AbsoluteSize] = callback,
	}, children)
end

return React.memo(GameTileThumbnailBadges)