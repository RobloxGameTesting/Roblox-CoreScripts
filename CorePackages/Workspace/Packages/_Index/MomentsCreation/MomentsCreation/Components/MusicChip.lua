local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local BuilderIcons = require(parent.BuilderIcons)
local Foundation = require(parent.Foundation)
local React = require(parent.React)

local Icon = Foundation.Icon
local Text = Foundation.Text
local View = Foundation.View

local MusicNote = BuilderIcons.Icon.MusicNote
local IconName = Foundation.Enums.IconName
local IconSize = Foundation.Enums.IconSize
local useTokens = Foundation.Hooks.useTokens
local useMusicInfo = require(MomentsCreation.Hooks.useMusicInfo)

local function MusicChip(props)
	local musicInfo = useMusicInfo(props.musicAssetId)
	local tokens = useTokens()
	local tag = {
		["row align-x-center align-y-center gap-medium size-0-800 auto-x padding-y-xsmall radius-circle bg-over-media-0"] = true,
		["padding-x-medium"] = props.onRemove == nil,
		["padding-left-medium padding-right-small"] = props.onRemove ~= nil,
	}

	return React.createElement(View, {
		tag = tag,
		LayoutOrder = 1,
		onActivated = props.onActivated,
	}, {
		Icon = React.createElement(Icon, {
			name = MusicNote,
			LayoutOrder = 1,
			size = Foundation.Enums.IconSize.Small,
		}),

		MusicTitle = React.createElement(Text, {
			tag = "auto-xy text-caption-medium text-align-x-left text-align-y-center text-truncate-split content-action-standard",
			sizeConstraint = { MaxSize = Vector2.new(100, math.huge) },
			LayoutOrder = 2,
			Text = musicInfo and musicInfo.Title or "",
		}),

		RemoveButton = if props.onRemove
			then React.createElement(View, {
				backgroundStyle = { Color3 = Color3.new(0, 0, 0) },
				LayoutOrder = 3,
				onActivated = props.onRemove,
				stroke = {
					Color = tokens.Color.Stroke.Default.Color3,
					Transparency = tokens.Color.Stroke.Default.Transparency,
					Thickness = tokens.Stroke.Standard,
				},
				tag = "align-x-center align-y-center size-500-500 radius-circle",
				testId = "music-chip-remove-button",
			}, {
				RemoveIcon = React.createElement(Icon, {
					name = IconName.X,
					size = IconSize.XSmall,
					style = tokens.Color.Content.Emphasis,
					testId = "music-chip-remove-button-icon",
				}),
			})
			else nil,
	})
end

return MusicChip