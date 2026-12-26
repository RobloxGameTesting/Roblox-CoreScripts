local ServerTriggeredModals = script:FindFirstAncestor("ServerTriggeredModals")
local parent = ServerTriggeredModals.Parent

local React = require(parent.React)
local SduiSharedUtilities = require(parent.SduiSharedUtilities)
local SduiFeatureEntryPoint = SduiSharedUtilities.SduiFeatureEntryPoint

local PromptStyle = require(script.Parent.SduiV2.PromptStyle)
local usePromptEntries = require(script.Parent.SduiV2.usePromptEntries)
local FFlagPromptsActionEventLogging = require(ServerTriggeredModals.Flags.FFlagPromptsActionEventLogging)

local function PromptsSystemBanner(props)
	local promptEntries = usePromptEntries(props.configKey, PromptStyle.SystemBanner)
	local promptEntry = promptEntries[1]

	if not promptEntry then
		return props.contentSlot
	end

	local createElement = React.createElement
	local props2 = {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
	}
	local layout = React.createElement("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		SortOrder = Enum.SortOrder.LayoutOrder,
	})
	local reactCreateElement = React.createElement
	local configKey = props.configKey
	local identifier = promptEntry.identifier
	local appPage = props.appPage
	local additionalAnalyticsData

	if FFlagPromptsActionEventLogging then
		additionalAnalyticsData = {
			promptInstanceId = if promptEntry.identifier then promptEntry.identifier else nil,
		}
	else
		additionalAnalyticsData = nil
	end

	local props3 = {
		configKey = configKey,
		identifier = identifier,
		appPage = appPage,
		additionalAnalyticsData = additionalAnalyticsData, shouldDisplayLoading = false, shouldDisplayError = false, LayoutOrder = 1,
	}

	local children = {
		Layout = layout,
		SystemBanner = reactCreateElement(SduiFeatureEntryPoint, props3),

		ContentContainer = React.createElement(
			"Frame",
			{
				LayoutOrder = 2,
				Size = UDim2.new(1, 0, 0, 0),
				BackgroundTransparency = 1,
			},
			{
				UIFlexItem = React.createElement("UIFlexItem", { FlexMode = Enum.UIFlexMode.Fill }),
				Content = props.contentSlot,
			}
		),
	}
	return createElement("Frame", props2, children)
end

return PromptsSystemBanner