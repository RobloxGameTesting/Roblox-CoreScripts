local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Foundation = require(parent.Foundation)
local MomentsCommon = require(parent.MomentsCommon)
local MomentsTypes = require(parent.MomentsTypes)
local React = require(parent.React)

local View = Foundation.View

local MusicThumbnailIcon = MomentsCommon.Components.MusicThumbnailIcon
local MusicThumbnailIconSize = MomentsCommon.Enums.MusicThumbnailIconSize

local useMusicInfo = require(Moments.Hooks.useMusicInfo)
local MusicModal = require(Moments.Components.MusicModal)
local FFlagMomentsActionRailSpacing = require(Moments.Flags.FFlagMomentsActionRailSpacing)

local function MusicButton(props)
	local moment = props.moment
	local state, setState = React.useState(false)

	local assetId = React.useMemo(function()
		if moment == nil then
			return nil
		end
		local edits = moment.metadata.edits
		if edits == nil then
			return nil
		end
		local music = edits.music
		if music == nil then
			return nil
		end
		return music.assetId
	end, { moment })

	local musicInfo = useMusicInfo(assetId)

	local onActivated = React.useCallback(function()
		setState(true)
	end, {})

	local onClose = React.useCallback(function()
		setState(false)
	end, {})

	if musicInfo == nil then
		return nil
	end

	return React.createElement(React.Fragment, nil, {
		Button = React.createElement("CanvasGroup", {
			BackgroundTransparency = 1,
			GroupTransparency = props.animationRatio,
			LayoutOrder = props.LayoutOrder,
			Size = UDim2.fromOffset(0, 0),
			AutomaticSize = Enum.AutomaticSize.XY,
		}, {
			Inner = React.createElement(
				View,
				{
					isDisabled = props.isDisabled,
					onActivated = onActivated,
					tag = FFlagMomentsActionRailSpacing and "align-x-center align-y-center size-1000-1000 radius-medium"
						or "align-x-center align-y-center size-1200-1200 radius-medium",
				},
				{
					MusicThumbnail = React.createElement(MusicThumbnailIcon, {
						assetId = musicInfo.AssetId,
						size = MusicThumbnailIconSize.Small,
					}),
				}
			),
		}),

		Modal = if state
			then React.createElement(MusicModal, {
				musicInfo = musicInfo,
				onClose = onClose,
			})
			else nil,
	})
end

return React.memo(MusicButton)