local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local MomentsCommon = require(parent.MomentsCommon)
local MomentsTypes = require(parent.MomentsTypes)
local SignalsReact = require(parent.SignalsReact)

local MomentContext = require(script.Parent.Parent.Parent.MomentContext)
local FFlagMomentsServeEDPVideos = require(parent.SharedFlags).FFlagMomentsServeEDPVideos
local FFlagMomentsRenderAvatarPostsInFeed = require(parent.SharedFlags).FFlagMomentsRenderAvatarPostsInFeed
local FFlagMomentsReactionCountOpensPostInsights = require(Moments.Flags.FFlagMomentsReactionCountOpensPostInsights)
local FFlagMomentsReactionCountAnalytics = require(Moments.Flags.FFlagMomentsReactionCountAnalytics)
local CreatorAttribution = require(script.Parent.CreatorAttribution)
local DebugInfo = require(script.Parent.DebugInfo)
local Description = require(script.Parent.Description)
local Reactions = require(script.Parent.Reactions)
local StatusChip = require(script.Parent.StatusChip)

local useMomentsSession = require(Moments.Stores.GetMomentsStore.MomentsSessionContext).useMomentsSession

local View = Foundation.View

local GetMomentsCapabilities = MomentsCommon.Stores.GetMomentsCapabilities
local useSignalState = SignalsReact.useSignalState

local function VideoInfo(props)
	local moment = MomentContext.useMoment()
	local kind = useSignalState(moment.store.getData).kind
	local isExperience = kind == "experience" or FFlagMomentsRenderAvatarPostsInFeed and kind == "avatar"

	local isEdpVideo
	if FFlagMomentsServeEDPVideos then
		isEdpVideo = props.moment ~= nil and props.moment.entityType == "edpVideo"
	end

	local signalState = useSignalState(GetMomentsCapabilities(false).getIsEngagementMetricsEnabled)

	local momentsSession = useMomentsSession()

	local signalState2 = useSignalState(momentsSession.getHideDetails)
	local children = {}
	if not signalState2 then
		children.DebugInfo = React.createElement(DebugInfo, { LayoutOrder = 0 })

		if isExperience and (not FFlagMomentsServeEDPVideos or not isEdpVideo) then
			children.CreatorAttribution = React.createElement(CreatorAttribution, {
				LayoutOrder = 1,
			})
		else
			children.CreatorAttribution = nil
		end

		children.Description = React.createElement(Description, { LayoutOrder = 2 })
		if isExperience and signalState then
			children.Reactions = React.createElement(Reactions, {
				LayoutOrder = 3,
				moment = if FFlagMomentsReactionCountOpensPostInsights or FFlagMomentsReactionCountAnalytics
					then props.moment
					else nil,
			})
		else
			children.Reactions = nil
		end

		children.StatusChip = React.createElement(StatusChip, { LayoutOrder = 4 })
	end

	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		tag = "col align-x-left align-y-bottom grow gap-small auto-y",
	}, children)
end

return React.memo(VideoInfo)