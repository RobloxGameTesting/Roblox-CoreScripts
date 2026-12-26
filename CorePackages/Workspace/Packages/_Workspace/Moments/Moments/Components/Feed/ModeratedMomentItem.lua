local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Players = game:GetService("Players")

local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local MomentsCommon = require(parent.MomentsCommon)
local MomentsTypes = require(parent.MomentsTypes)
local React = require(parent.React)

local Image = Foundation.Image
local Skeleton = Foundation.Skeleton
local View = Foundation.View
local Text = Foundation.Text

local useImageLoadingState = MomentsCommon.Hooks.useImageLoadingState
local useLocalization = Localization.Hooks.useLocalization

local Constants = require(Moments.Constants)

local options = {
	moderatedBody = "Feature.Moments.Label.ModeratedRodeoBody",
	unavailableBody = "Feature.Moments.Label.MomentUnavailableDefault",
}

local function ModeratedMomentItem(props)
	local localization = useLocalization(options)
	local localPlayer = Players.LocalPlayer
	local userId = if localPlayer then localPlayer.UserId else nil

	local result = React.useMemo(function()
		return userId ~= nil and props.creatorId == userId
	end, { props.creatorId, userId or false })

	local image = "rbxthumb://type=Asset&id=" .. props.moment.assetId .. "&w=480&h=270"
	local imageLoadingState = useImageLoadingState(if result then image else nil)

	local content
	if result then
		content = React.createElement(Image, {
			Size = UDim2.fromScale(1, 1),
			ScaleType = Enum.ScaleType.Crop,
			Image = image,
		}, {
			Skeleton =
				if not imageLoadingState then React.createElement(Skeleton, {
					Size = UDim2.fromScale(1, 1),
				}) else nil,
		})
	end

	return React.createElement(
		View,
		{ tag = "position-center-center anchor-center-center size-full" },
		{
			OverlayText = React.createElement(View, {
				sizeConstraint = { MaxSize = Constants.MaxSize.BottomUI },
				tag = "col flex-evenly align-x-center position-center-center anchor-center-center size-full padding-xlarge",
				testId = "--moments-moderated-overlay-text",
				ZIndex = 3,
			}, {
				Text = React.createElement(Text, {
					Text = if result then localization.moderatedBody else localization.unavailableBody,
					tag = "auto-xy text-wrap",
					LayoutOrder = 1,
				}),
			}),

			Overlay = React.createElement(View, {
				tag = "position-center-center anchor-center-center size-full bg-over-media-0",
				ZIndex = 2,
			}),

			Content = content,
		}
	)
end

return ModeratedMomentItem