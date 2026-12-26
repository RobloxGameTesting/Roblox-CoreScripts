local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local MomentsCommon = require(parent.MomentsCommon)
local FFlagProfileRenderAvatarMoments = require(parent.SharedFlags).FFlagProfileRenderAvatarMoments
local FFlagMomentsAvatarSceneStage = require(Moments.Flags.FFlagMomentsAvatarSceneStage)

local MomentItem = require(Moments.Components.Feed.Items.Moment.MomentItem)
local MomentContext = require(Moments.Components.Feed.Items.Moment.MomentContext)
local GetMomentsPreferencesStore = require(Moments.Stores.GetMomentsPreferencesStore)
local MomentsTypes = require(parent.MomentsTypes)

local function AvatarMomentView(props)
	local element = React.createElement(MomentsCommon.Media.MomentMediaView, {
		momentId = props.moment.momentId,
		suppressTapToToggle = true,
		getScaleType = GetMomentsPreferencesStore(false).getMediaScaleType,
	})
	if FFlagMomentsAvatarSceneStage and props.viewportFrameRef ~= nil then
		element = React.createElement(
			Foundation.View,
			{
				backgroundStyle = { Transparency = 1 },
				tag = "size-full",
			},
			{
				SceneViewport = React.createElement("ViewportFrame", {
					BackgroundTransparency = 1,
					Size = UDim2.fromScale(1, 1),
					ZIndex = 0,
					ref = props.viewportFrameRef,
				}, {
					WorldModel = React.createElement("WorldModel", { ref = props.worldModelRef }),
				}),
				Media = element,
			}
		)
	end

	return React.createElement(Foundation.View, {
		backgroundStyle = { Transparency = 1 },
		tag = "size-full",

		ref = if FFlagProfileRenderAvatarMoments or FFlagMomentsAvatarSceneStage then props.pageRef else nil,
	}, {
		Moment = React.createElement(MomentItem, {
			data = props.data,
			moment = props.moment,
			mediaSurface = element,
			isStaticMedia = true,
			isWorkspaceRendered = true,
		}),
	})
end

return AvatarMomentView