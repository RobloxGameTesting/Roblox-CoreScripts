local SduiSharedContent = script:FindFirstAncestor("SduiSharedContent")
local parent = SduiSharedContent.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local ViewportVisibilityImpressionsDetector = require(parent.Impressions).ViewportVisibilityImpressionsDetector

local View = Foundation.View

local function SduiViewportVisibility(props)
	local ref = React.useRef(nil)
	local hasOnView = props.onView ~= nil

	local visibilityThreshold = math.clamp(props.visibilityThreshold or 0.5, 0.01, 1)

	local content = React.createElement(View, {
		tag = props.tag or "size-full-0 auto-y",
		LayoutOrder = props.layoutOrder,
		Visible = props.visible,
		ref = if hasOnView then ref else nil,
	}, { Content = props.contentComponent })

	if not hasOnView then
		return content
	end

	return React.createElement(React.Fragment, nil, {
		Content = content,
		Detector = React.createElement(ViewportVisibilityImpressionsDetector, {
			targetRef = ref,
			onImpression = props.onView,
			threshold = visibilityThreshold,
		}),
	})
end

return React.memo(SduiViewportVisibility)