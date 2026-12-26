local SduiSharedContent = script:FindFirstAncestor("SduiSharedContent")
local parent = SduiSharedContent.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local ViewportVisibilityImpressionsDetector = require(parent.Impressions).ViewportVisibilityImpressionsDetector

local SystemBanner = Foundation.SystemBanner

local function SduiSystemBanner(props)
	local ref = React.useRef(nil)
	local hasOnView = props.onView ~= nil

	local banner = React.createElement(SystemBanner, {
		severity = props.severity,
		variant = props.variant,
		title = props.title,
		description = props.description,
		actions = props.actions,
		onClose = props.onClose,
		AnchorPoint = props.anchorPoint,
		LayoutOrder = props.layoutOrder,
		Position = props.position,
		Visible = props.visible,
		ZIndex = props.zIndex,
		testId = props.testId,
		ref = if hasOnView then ref else nil,
	})

	if not hasOnView then
		return banner
	end

	return React.createElement(React.Fragment, nil, {
		Banner = banner,
		OnViewDetector = React.createElement(ViewportVisibilityImpressionsDetector, {
			targetRef = ref,
			onImpression = props.onView,
		}),
	})
end

return React.memo(SduiSystemBanner)