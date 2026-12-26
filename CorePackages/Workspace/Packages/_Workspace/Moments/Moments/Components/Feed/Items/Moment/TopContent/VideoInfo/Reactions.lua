local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)

local Foundation = require(parent.Foundation)
local MomentsCommon = require(parent.MomentsCommon)
local MomentsTypes = require(parent.MomentsTypes)
local FFlagMomentsFeedHeartReactions = require(Moments.Flags.FFlagMomentsFeedHeartReactions)
local FFlagMomentsUseSharedReactions = require(Moments.Flags.FFlagMomentsUseSharedReactions)
local FFlagMomentsCreatorAnalytics = require(Moments.Flags.FFlagMomentsCreatorAnalytics)
local FFlagMomentsReactionCountOpensPostInsights = require(Moments.Flags.FFlagMomentsReactionCountOpensPostInsights)
local FFlagMomentsReactionCountAnalytics = require(Moments.Flags.FFlagMomentsReactionCountAnalytics)
local GetFFlagMomentsCoachmarkPersistence = MomentsCommon.Flags.GetFFlagMomentsCoachmarkPersistence

local Text = Foundation.Text
local View = Foundation.View
local StateLayerAffordance = Foundation.Enums.StateLayerAffordance

local useTokens = Foundation.Hooks.useTokens
local useSignalBinding = SignalsReact.useSignalBinding
local useSignalState = SignalsReact.useSignalState

local reaction =
	if FFlagMomentsUseSharedReactions then require(parent.Reactions.Reaction) else MomentsCommon.Components.Reaction
local ReactionSize = MomentsCommon.Enums.ReactionSize
local EventNames = MomentsCommon.Analytics.EventNames
local fireAnalyticsEvent = MomentsCommon.Analytics.fireAnalyticsEvent
local RecommendationSource = MomentsCommon.Analytics.RecommendationSource

local MomentContext = require(script.Parent.Parent.Parent.MomentContext)
local reactionTruthTable = require(script.Parent.Parent.Parent.Reactions.reactionTruthTable)
local ReactionsSheet = require(Moments.Components.ReactionsSheet)
local getColorStyleWithTransparency = require(Moments.Utils.getColorStyleWithTransparency)
local getLocalUserId = require(Moments.Utils.getLocalUserId)
local makeFeedActionFields = require(Moments.Analytics.makeFeedActionFields)
local getPostInsightsPageStore = require(Moments.Components.PostInsights.getPostInsightsPageStore)
local dismissPostInsightsCoachmark = require(Moments.Components.PostInsights.dismissPostInsightsCoachmark)
local useFeedOptional = require(Moments.Components.Feed.FeedContext).useFeedOptional

local function formatCount(p: number?): string -- 1 equivalent call inferred from this helper
	if p == nil then
		return ""
	end
	if p >= 1_000_000 then
		return string.format("%.1fM", p / 1_000_000)
	elseif p >= 1000 then
		return string.format("%.1fK", p / 1000)
	end
	return tostring(p)
end

local function Reactions(props)
	local tokens = useTokens()
	local moment = MomentContext.useMoment()

	local state, setState = React.useState(false)

	local signalBinding = useSignalBinding(moment.store.getReactionCount)

	local signalState = useSignalState(moment.store.getIndividualReactionCounts)

	local reactionCounts = if FFlagMomentsFeedHeartReactions
		then React.useMemo(function()
			return reactionTruthTable.foldDisplayReactionCounts(signalState)
		end, { signalState })
		else signalState

	local animationRatio = moment.animationRatio

	local imageStyle = animationRatio:map(function(value: number)
		return getColorStyleWithTransparency(tokens.Color.Content.Emphasis, value)
	end)

	local callback = React.useCallback(function()
		setState(true)
	end, {})

	local onClose = React.useCallback(function()
		setState(false)
	end, {})

	local propsMoment = props.moment

	local callback2
	if FFlagMomentsReactionCountOpensPostInsights then
		local feedOptional = useFeedOptional()

		local isProfile = FFlagMomentsCreatorAnalytics
			and propsMoment ~= nil
			and propsMoment.creatorId == getLocalUserId()
			and feedOptional ~= nil
			and feedOptional.recommendationSource == RecommendationSource.Profile

		local callback3 = React.useCallback(function()
			if propsMoment == nil then
				return
			end
			if GetFFlagMomentsCoachmarkPersistence() then
				dismissPostInsightsCoachmark()
			end
			getPostInsightsPageStore(false).open({ moment = propsMoment, momentStore = moment.store })
		end, { propsMoment or false, moment.store })

		callback2 = if isProfile then callback3 else nil
	end

	local callback3
	if FFlagMomentsReactionCountAnalytics then
		callback3 = React.useCallback(function()
			if propsMoment == nil then
				return
			end
			local recommendationMetadata = propsMoment.recommendationMetadata
			local feedActionFields = makeFeedActionFields(
				propsMoment.momentId,
				if recommendationMetadata ~= nil then recommendationMetadata.feedItemId else nil,
				if recommendationMetadata ~= nil then recommendationMetadata.tracingId else nil,
				"reaction_count"
			)
			if feedActionFields ~= nil then
				feedActionFields.isOwnMoment = tostring(propsMoment.creatorId == getLocalUserId())
				fireAnalyticsEvent(EventNames.FeedReactionCountPressed, feedActionFields)
			end
		end, { propsMoment or false })
	end

	local callback4
	if FFlagMomentsReactionCountOpensPostInsights or FFlagMomentsReactionCountAnalytics then
		callback4 = React.useCallback(function()
			if callback3 ~= nil then
				callback3()
			end
			if callback2 ~= nil then
				callback2()
			else
				callback()
			end
		end, { callback3 or false, callback2 or false, callback })
	end

	local children = {}
	for i = 1, math.min(3, #reactionCounts) do
		local reactionCount = reactionCounts[i]
		children["Reaction" .. i] = React.createElement(reaction, {
			LayoutOrder = i,
			reactionType = reactionCount.reaction,
			size = ReactionSize.Small,
			imageStyle = imageStyle,
		})
	end

	return React.createElement(React.Fragment, nil, {
		ReactionsLine = React.createElement(View, {
			LayoutOrder = props.LayoutOrder,
			tag = "row align-x-left align-y-center gap-small auto-xy",
			onActivated = if FFlagMomentsReactionCountOpensPostInsights or FFlagMomentsReactionCountAnalytics
				then callback4
				else callback,

			stateLayer = { affordance = StateLayerAffordance.None },
			Visible = signalBinding:map(function(value: number?)
				return value ~= nil
			end),
		}, {
			Facepile = React.createElement(
				View,
				{ LayoutOrder = 1, tag = "row align-x-left align-y-center gap-xxsmall auto-xy" },
				children
			),

			Count = React.createElement(Text, {
				LayoutOrder = 2,
				tag = "auto-xy text-body-medium text-align-x-left text-align-y-center content-default",
				Text = signalBinding:map(function(value: number?)
					return `{formatCount(value)} reactions` -- inferred equivalent call
				end),
				textStyle = animationRatio:map(function(value: number)
					return getColorStyleWithTransparency(tokens.Color.Content.Default, value)
				end),
			}),
		}),

		Modal = if state
			then React.createElement(ReactionsSheet, {
				reactionCounts = reactionCounts,
				onClose = onClose,
			})
			else nil,
	})
end

return React.memo(Reactions)