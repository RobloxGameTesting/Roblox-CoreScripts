local SduiSharedUtilities = script:FindFirstAncestor("SduiSharedUtilities")
local parent = SduiSharedUtilities.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Loading = Foundation.Loading
local SduiFeatureErrorUi = require(SduiSharedUtilities.ui.SduiFeatureErrorUi)
local SduiIntegrationTypes = require(SduiSharedUtilities.SduiIntegrationTypes)

local SharedFlags = require(parent.SharedFlags)

local FFlagSduiFeatureEntryPointTakesAbsoluteSizeHandler = SharedFlags.FFlagSduiFeatureEntryPointTakesAbsoluteSizeHandler

local function SduiFeatureEntryPointUi(props, ref)
	return React.createElement("Frame", {
		Size = if props.Size then props.Size else UDim2.new(1, 0, 0, 0),
		AutomaticSize = if props.AutomaticSize then props.AutomaticSize else Enum.AutomaticSize.Y,
		Position = props.Position,
		LayoutOrder = props.LayoutOrder,
		BorderSizePixel = 0,
		BackgroundTransparency = 1,
		[React.Change.AbsoluteSize] =
			if FFlagSduiFeatureEntryPointTakesAbsoluteSizeHandler then props.onAbsoluteSizeChange else nil,

		ref = ref,
	}, {
		Content = if props.uiStatus == "Loading" and props.shouldDisplayLoading
			then (if props.loadingSlot then props.loadingSlot else React.createElement(Loading, {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				testId = "sdui-feature-entry-point-loading",
			}))
			elseif props.uiStatus == "Error" and props.shouldDisplayError
			then (if props.errorSlot then props.errorSlot else React.createElement(SduiFeatureErrorUi, {
				onRetry = props.onRetry,
			}))
			elseif props.uiStatus == "Resolved" then props.contentSlot
			else nil,
	})
end

return React.forwardRef(SduiFeatureEntryPointUi)