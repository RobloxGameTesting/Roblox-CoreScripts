local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local React = require(parent.React)
local RoactNavigation = require(parent.RoactNavigation)

local SocialServerDrivenUi = require(parent.SocialServerDrivenUi)
local RobloxAppHooks = require(parent.RobloxAppHooks)
local SocialSduiComponentWrapper = SocialServerDrivenUi.SocialSduiComponentWrapper
local useProfileAnalyticsContext = require(ProfilePlatform.Contexts.useProfileAnalyticsContext)
local useDynamicSizeMargin = require(ProfilePlatform.Hooks.useDynamicSizeMargin)
local useProfileCompletionSduiContext = require(ProfilePlatform.Hooks.useProfileCompletionSduiContext)
local useProfileCompletionData = require(ProfilePlatform.Hooks.useProfileCompletionData)
local Enums = require(ProfilePlatform.Common.Enums)

local useScreenSize = RobloxAppHooks.useScreenSize

local function ProfileCompletionContainer(props)
	local profileAnalyticsContext = useProfileAnalyticsContext()
	local screenSize = useScreenSize()
	local dynamicSizeMargin, fn = useDynamicSizeMargin()

	local containerWidth, setContainerWidth = React.useState(screenSize.X)
	local sduiContext = useProfileCompletionSduiContext({
		sideMargin = dynamicSizeMargin,
		containerWidth = containerWidth,
	})

	local analyticsContext = React.useMemo(function()
		return { collectionPosition = props.layoutOrder }
	end, { props.layoutOrder })

	local ref = React.useRef(nil)
	local onFrameResized = React.useCallback(function(guiObject)
		fn(guiObject)
		setContainerWidth(guiObject.AbsoluteSize.X)
	end, { fn, setContainerWidth })

	React.useEffect(function()
		SocialServerDrivenUi.registerSocialActions()
	end, {})

	local sduiComponentConfig, onDidFocus = useProfileCompletionData()

	return React.createElement(React.Fragment, nil, {
		NavEvents = React.createElement(RoactNavigation.NavigationEvents, {
			onDidFocus = onDidFocus,
		}),
		Content = if sduiComponentConfig
			then React.createElement(SocialSduiComponentWrapper, {
				layoutOrder = props.layoutOrder,
				sduiContext = sduiContext,
				sduiComponentConfig = sduiComponentConfig,
				pageSideMargin = dynamicSizeMargin,
				onFrameResized = onFrameResized,
				verticalScrollingFrameRef = ref,
				scrollViewPositionChangedSignal = profileAnalyticsContext.scrollViewPositionChangedSignal,
				analyticsContext = analyticsContext,
				debugName = Enums.Components.ProfileCompletion,
				testId = "profile-completion",
			})
			else nil,
	})
end

return React.memo(ProfileCompletionContainer)