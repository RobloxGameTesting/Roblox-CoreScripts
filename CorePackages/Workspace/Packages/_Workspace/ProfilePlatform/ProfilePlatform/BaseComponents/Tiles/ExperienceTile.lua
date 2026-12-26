local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local React = require(parent.React)

local UIBlox = require(parent.UIBlox)
local ExperienceTileV3 = UIBlox.App.Tile.ExperienceTileV3
local useStyle = UIBlox.Core.Style.useStyle

local UserLib = require(parent.UserLib)
local Constants = UserLib.Utils.Constants
local GameTile = require(parent.GameTile)
local GameStats = GameTile.GameStats
local RoactUtils = require(parent.RoactUtils)
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector

local FFlagProfilePlatformEnableExperiencesFooter = require(ProfilePlatform.Flags.FFlagProfilePlatformEnableExperiencesFooter)

local LuaSocialLibrariesDeps = require(parent.LuaSocialLibrariesDeps)
local getDeepValue = LuaSocialLibrariesDeps.SocialLibraries.config({}).Dictionary.getDeepValue

local Types = require(ProfilePlatform.Common.Types)

local useSetupImpressionsTileTagging = require(ProfilePlatform.Hooks.useSetupImpressionsTileTagging)

local getRbxthumbWithTypeSizeAndOptions = UserLib.Utils.getRbxthumbWithTypeSizeAndOptions

local v = {}

local function ExperienceTile(props)
	local style = useStyle()

	local ref = React.useRef(nil)
	useSetupImpressionsTileTagging(ref, props.impressionsTag, props.index)

	local gameIcon = Constants.RbxthumbTypes.GameIcon
	local rbxthumb = getRbxthumbWithTypeSizeAndOptions(props.item.experienceId, gameIcon, 150)

	local entry
	local v2 = props.showFooter and FFlagProfilePlatformEnableExperiencesFooter
	if v2 then
		local result = useSelector(function(p)
			return getDeepValue(p, "GameVotes") or v
		end)

		entry = result[props.item.experienceId]
	end

	return React.createElement("Frame", {
		LayoutOrder = props.index,
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		ref = ref,
	}, {
		Tile = React.createElement(ExperienceTileV3, {
			contextTextLineCount = 1,
			experienceName = props.item.name,
			thumbnail = rbxthumb,
			hasBackground = false,
			isHoverEnabled = false,
			hasOutline = false,
			onActivated = props.onActivated,
			styleProps = {
				bottomContentPadding = {
					Left = 0,
					Right = 0,
					Top = style.Tokens.Padding.Small,
					Bottom = style.Tokens.Padding.Small,
				},
			},
			footer = if v2
				then React.createElement(GameStats, {
					isGridTile = true,
					stats = {
						totalUpVotes = entry and entry.upVotes or 0,
						totalDownVotes = entry and entry.downVotes or 0,
						playerCount = props.item.playing,
					},
				})
				else nil,

			footerHeight = if v2 then 32 else nil,
		}),
	})
end

return ExperienceTile