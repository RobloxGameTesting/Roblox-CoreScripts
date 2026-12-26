local ServerTriggeredModals = script:FindFirstAncestor("ServerTriggeredModals")
local parent = ServerTriggeredModals.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local AppNavBar = require(parent.AppNavBar)
local SduiSharedUtilities = require(parent.SduiSharedUtilities)
local SignalsReact = require(parent.SignalsReact)
local RobloxAppHooks = require(parent.RobloxAppHooks)

local View = Foundation.View
local SduiFeatureEntryPoint = SduiSharedUtilities.SduiFeatureEntryPoint
local useComponentConfig = SduiSharedUtilities.useComponentConfig
local useStatusBarHeight = RobloxAppHooks.useStatusBarHeight
local useTopBarHeight = RobloxAppHooks.useTopBarHeight
local VisibilityControl = AppNavBar.VisibilityControl
local FFlagPromptsActionEventLogging = require(ServerTriggeredModals.Flags.FFlagPromptsActionEventLogging)

local function noopGetter()
	return nil
end

local function SurfaceBanner(props)
	local statusBarHeight = useStatusBarHeight()
	local topBarHeight = useTopBarHeight()
	local state, setState = React.useState(0)
	local headerBinding = VisibilityControl.getHeaderBinding()

	local hasIdentifier = props.identifier ~= nil
	local componentConfig = useComponentConfig(props.configKey, props.identifier)
	local componentConfig2 = if hasIdentifier then componentConfig else nil
	local backgroundStyle
	if componentConfig2 and componentConfig2.props then
		backgroundStyle = componentConfig2.props.backgroundStyle
	end

	local v
	if componentConfig2 and componentConfig2.propSignals and componentConfig2.propSignals.backgroundStyle then
		v = componentConfig2.propSignals.backgroundStyle
	else
		v = noopGetter
	end

	local signalState = SignalsReact.useSignalState(v)
	local backgroundStyle2
	if backgroundStyle ~= nil then
		backgroundStyle2 = backgroundStyle
	elseif signalState ~= nil then
		backgroundStyle2 = signalState.data
	end

	local position = headerBinding:map(function(value: number)
		return UDim2.new(0, 0, 0, math.max(statusBarHeight, value * topBarHeight))
	end)

	local size = headerBinding:map(function(value: number)
		return UDim2.new(1, 0, 0, math.max(0, statusBarHeight - value * topBarHeight))
	end)

	local surfaceBannerContent = props.surfaceBannerContent
	local canvasTopPadding = surfaceBannerContent
		and surfaceBannerContent.props
		and surfaceBannerContent.props.canvasTopPadding
		or 0

	local content
	if surfaceBannerContent then
		content = React.cloneElement(surfaceBannerContent, { canvasTopPadding = canvasTopPadding + state })
	end

	local createElement = React.createElement
	local props2 = { tag = "size-full" }

	local filler
	if hasIdentifier then
		filler = React.createElement(View, {
			backgroundStyle = backgroundStyle2,
			AnchorPoint = Vector2.new(0, 1),
			Position = position,
			Size = size,
			ZIndex = 2,
		})
	end

	local reactCreateElement = React.createElement
	local props3 = {
		Position = position,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		ZIndex = 2,
		onAbsoluteSizeChanged = function(guiObject)
			setState(guiObject.AbsoluteSize.Y)
		end,
	}
	local surfaceBanner

	if hasIdentifier then
		local createElement2 = React.createElement
		local configKey = props.configKey
		local identifier = props.identifier
		local appPage = props.appPage
		local additionalAnalyticsData

		if FFlagPromptsActionEventLogging then
			additionalAnalyticsData = {
				promptInstanceId = if props.identifier then props.identifier else nil,
			}
		else
			additionalAnalyticsData = nil
		end

		local props4 = {
			configKey = configKey,
			identifier = identifier,
			appPage = appPage,
			additionalAnalyticsData = additionalAnalyticsData, shouldDisplayLoading = false, shouldDisplayError = false,
		}

		surfaceBanner = createElement2(SduiFeatureEntryPoint, props4)
	else
		surfaceBanner = nil
	end

	local children = { SurfaceBanner = surfaceBanner }
	local children2 = {
		Content = content,
		Filler = filler,
		Banner = reactCreateElement(View, props3, children),
	}
	return createElement(View, props2, children2)
end

return React.memo(SurfaceBanner)