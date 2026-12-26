local AppBlox = script:FindFirstAncestor("AppBlox")
local parent = AppBlox.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)

local View = Foundation.View
local StateLayerAffordance = Foundation.Enums.StateLayerAffordance

local DetailsPageLayoutContext = require(script.Parent.DetailsPageLayoutContext)

local function DetailsPageLayoutActions(props, ref)
	local detailsPageLayout = React.useContext(DetailsPageLayoutContext)
	local setHasActions = detailsPageLayout.setHasActions
	local setActionBarHeight = detailsPageLayout.setActionBarHeight
	local testId = detailsPageLayout.testId

	assert(
		setHasActions and setActionBarHeight and testId,
		"DetailsPageLayout.Actions must be used within DetailsPageLayout.Root"
	)

	React.useEffect(function()
		setHasActions(true)
		return function()
			setHasActions(false)
			setActionBarHeight(0)
		end
	end, {})

	return React.createElement(View, {
		tag = "row size-full-0 auto-y bg-surface-0 stroke-muted stroke-standard position-bottom-left anchor-bottom-left align-y-center gap-small align-x-center padding-top-large padding-bottom-medium padding-x-large",
		onAbsoluteSizeChanged = function(guiObject)
			setActionBarHeight(guiObject.AbsoluteSize.Y)
		end,
		ZIndex = 2,
		testId = if testId then `{testId}--actions` else nil,
		onActivated = function() end,
		selection = { Selectable = false },
		stateLayer = { affordance = StateLayerAffordance.None },
		ref = ref,
	}, props.children)
end

return React.memo(React.forwardRef(DetailsPageLayoutActions))