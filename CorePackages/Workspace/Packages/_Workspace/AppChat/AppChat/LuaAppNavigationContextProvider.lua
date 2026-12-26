local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local React = require(parent.React)
local LuaAppNavigationContext = require(script.Parent.LuaAppNavigationContext)
local EnumScreens = require(script.Parent.EnumScreens)
local result = require(parent.Loggers).Logger:new(script.Name)
local EventNames = require(AppChat.Analytics.EventNames)
local useAnalytics = require(AppChat.Analytics.useAnalytics)

local OpenUnfilteredThreadsLearnMoreLink = require(AppChat.Conversations.Thunks.OpenUnfilteredThreadsLearnMoreLink)

local ChatPlacementContext = require(AppChat.Contexts.ChatPlacementContext)
local useChatPlacementContext = ChatPlacementContext.useChatPlacementContext
local isPlacementInExperience = ChatPlacementContext.isPlacementInExperience

function generateNavigateToGroups(navigateToLuaAppPages, current)
	return function()
		if current then
			current()
		end

		if navigateToLuaAppPages == nil then
			return
		end

		local navigateToLuaAppPage = navigateToLuaAppPages[EnumScreens.Groups]
		if navigateToLuaAppPage then
			result:info("Navigate To Groups from App Chat")
			navigateToLuaAppPage()
		else
			result:warning("Groups page was not set in navigateToLuaAppPages")
		end
	end
end

local function generateNavigateToUnfilteredThreadsLearnMore(dispatch, placementInExperience: boolean?) -- 1 equivalent call inferred from this helper
	return function(callback)
		if not dispatch then
			return
		end
		if placementInExperience then
			if callback then
				callback(EnumScreens.LearnMorePartialModal, {}, true)
			end
			return
		end
		dispatch(OpenUnfilteredThreadsLearnMoreLink())
	end
end

function LuaAppNavigationContextProvider(props)
	local ref = React.useRef(function() end)

	local chatPlacement = useChatPlacementContext().chatPlacement
	local placementInExperience = isPlacementInExperience(chatPlacement)

	local analytics = useAnalytics()
	if analytics then
		function ref.current()
			analytics.fireAnalyticsEvent(EventNames.ChatLandingGroupsBtnClicked)
		end
	end

	return React.createElement(
		LuaAppNavigationContext.Provider,
		{
			value = {
				navigateToGroups = generateNavigateToGroups(props.navigateToLuaAppPages, ref.current),
				navigateToUnfilteredThreadsLearnMore = generateNavigateToUnfilteredThreadsLearnMore( -- inferred equivalent call
					props.dispatch,
					placementInExperience
				),
			},
		},
		props.children
	)
end

return LuaAppNavigationContextProvider