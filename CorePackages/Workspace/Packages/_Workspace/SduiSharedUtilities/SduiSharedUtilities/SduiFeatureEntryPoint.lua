local SduiSharedUtilities = script:FindFirstAncestor("SduiSharedUtilities")
local parent = SduiSharedUtilities.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local SduiCoreSystem = require(parent.SduiCoreSystem)
local getSduiComponentWrapper = SduiCoreSystem.getSduiComponentWrapper

local SduiLoadTimer = require(SduiSharedUtilities.SduiLoadTimer)
local useCreateClientBindingSduiContext = require(SduiSharedUtilities.useCreateClientBindingSduiContext)
local useComponentConfig = require(SduiSharedUtilities.hooks.useComponentConfig)
local useComponentLifecycleTiming = require(SduiSharedUtilities.hooks.useComponentLifecycleTiming)
local useDataUpdatedTimestamp = require(SduiSharedUtilities.hooks.useDataUpdatedTimestamp)
local useLocalAnalyticsData = require(SduiSharedUtilities.hooks.useLocalAnalyticsData)
local useUiStatus = require(SduiSharedUtilities.hooks.useUiStatus)
local SduiIntegrationTypes = require(SduiSharedUtilities.SduiIntegrationTypes)
local useStatefulRef = require(SduiSharedUtilities.hooks.useStatefulRef)
local SduiFeatureEntryPointUi = require(SduiSharedUtilities.ui.SduiFeatureEntryPointUi)

local SharedFlags = require(parent.SharedFlags)

local FFlagSduiFeatureEntryPointTakesAbsoluteSizeHandler = SharedFlags.FFlagSduiFeatureEntryPointTakesAbsoluteSizeHandler

local function SduiFeatureEntryPoint(props, p)
	local configKey = props.configKey
	local appPage = props.appPage
	local shouldDisplayLoading = props.shouldDisplayLoading == nil or props.shouldDisplayLoading
	local shouldDisplayError = props.shouldDisplayError == nil or props.shouldDisplayError

	local componentConfig = useComponentConfig(configKey, props.identifier)

	useComponentLifecycleTiming(props.loadTimer, typeof(componentConfig) == "table")

	local dataUpdatedTimestamp = useDataUpdatedTimestamp(configKey, props.identifier)

	local uiStatus = useUiStatus(configKey)

	local statefulRef, ref = useStatefulRef(p)

	local sduiContext = useCreateClientBindingSduiContext(
		appPage,
		statefulRef,
		nil,
		dataUpdatedTimestamp,
		configKey,
		props.appCompositionEnabledOverride,
		props.routeName
	)

	local localAnalyticsData = useLocalAnalyticsData(configKey, appPage, props.additionalAnalyticsData)

	return React.createElement(SduiFeatureEntryPointUi, {
		onRetry = props.onRetry,
		contentSlot = if componentConfig
			then React.createElement(getSduiComponentWrapper(componentConfig), {
				debugName = `SduiFeatureEntryPoint-{configKey}`,
				componentConfig = componentConfig,
				sduiContext = sduiContext,
				localAnalyticsData = localAnalyticsData,
				extraLocalProps = props.extraLocalProps,
			})
			else nil,

		uiStatus = uiStatus,
		errorSlot = props.errorSlot,
		loadingSlot = props.loadingSlot,
		shouldDisplayLoading = shouldDisplayLoading,
		shouldDisplayError = shouldDisplayError,
		onAbsoluteSizeChange =
			if FFlagSduiFeatureEntryPointTakesAbsoluteSizeHandler then props.onAbsoluteSizeChange else nil,

		Size = if props.Size then props.Size else UDim2.new(1, 0, 0, 0),
		AutomaticSize = if props.AutomaticSize then props.AutomaticSize else Enum.AutomaticSize.Y,
		Position = props.Position,
		LayoutOrder = props.LayoutOrder,
		ref = ref,
	})
end
return React.memo(React.forwardRef(SduiFeatureEntryPoint))