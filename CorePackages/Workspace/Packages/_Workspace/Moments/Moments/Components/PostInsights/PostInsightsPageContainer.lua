local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)

local useSignalState = SignalsReact.useSignalState

local createPostInsightsPageStore = require(script.Parent.createPostInsightsPageStore)
local getPostInsightsPageStore = require(script.Parent.getPostInsightsPageStore)
local PostInsightsPageView = require(script.Parent.PostInsightsPageView)
local usePostInsightsPageViewModel = require(script.Parent.usePostInsightsPageViewModel)

local function PostInsightsPage(props)
	local postInsightsPageViewModel = usePostInsightsPageViewModel(props.context, props.onBack)
	return React.createElement(PostInsightsPageView, postInsightsPageViewModel)
end

local function PostInsightsPageContainer()
	local postInsightsPageStore = getPostInsightsPageStore(false)
	local signalState = useSignalState(postInsightsPageStore.getIsOpen)
	local context = useSignalState(postInsightsPageStore.getContext)

	if not signalState or context == nil then
		return nil
	end

	return React.createElement(PostInsightsPage, {
		key = context.moment.momentId,
		context = context,
		onBack = postInsightsPageStore.close,
	})
end

return React.memo(PostInsightsPageContainer)