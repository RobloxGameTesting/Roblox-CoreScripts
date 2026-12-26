local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local MomentsTypes = require(parent.MomentsTypes)

local FFlagMomentsServeEDPVideos = require(parent.SharedFlags).FFlagMomentsServeEDPVideos
local FFlagMomentsPostFeedbackFeedStatus = require(parent.SharedFlags).FFlagMomentsPostFeedbackFeedStatus
local FFlagMomentsReactionCountOpensPostInsights = require(Moments.Flags.FFlagMomentsReactionCountOpensPostInsights)
local FFlagMomentsReactionCountAnalytics = require(Moments.Flags.FFlagMomentsReactionCountAnalytics)

local View = Foundation.View

local ActionRail = require(script.Parent.ActionRail)
local MomentContext = require(script.Parent.Parent.MomentContext)
local VideoInfo = require(script.Parent.VideoInfo)

local function TopContent(props)
	local data = if FFlagMomentsPostFeedbackFeedStatus then MomentContext.useMoment().store.getData(false) else nil
	local isPending = data ~= nil and data.kind == "experience" and data.isPending == true

	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		tag = "row align-x-left align-y-bottom gap-large size-full-0 auto-y",
	}, {
		VideoInfo = React.createElement(VideoInfo, {
			LayoutOrder = 1,
			moment = if FFlagMomentsServeEDPVideos or FFlagMomentsReactionCountOpensPostInsights or FFlagMomentsReactionCountAnalytics
				then props.moment
				else nil,
		}),

		ActionRail = if isPending
			then nil
			else React.createElement(ActionRail, {
				LayoutOrder = 2,
				moment = props.moment,
				onOpenComments = props.onOpenComments,
			}),
	})
end

return React.memo(TopContent)