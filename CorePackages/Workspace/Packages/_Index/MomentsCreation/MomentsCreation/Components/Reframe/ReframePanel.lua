local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local ReframePanelView = require(MomentsCreation.Components.Reframe.ReframePanelView)
local CreationFlowTypes = require(MomentsCreation.Types.CreationFlowTypes)
local useReframePanelViewModel = require(MomentsCreation.Components.Reframe.useReframePanelViewModel)

local View = Foundation.View

local function ReframePanel(props)
	local reframePanelViewModel = useReframePanelViewModel(props.controller)

	return React.createElement(View, {
		LayoutOrder = props.layoutOrder,
		Size = if props.placement == "Beside" then UDim2.new(0, 384, 1, 0) else UDim2.fromScale(1, 0.4),
		testId = "moments-reframe-panel-container",
	}, {
		Panel = React.createElement(ReframePanelView, reframePanelViewModel),
	})
end

return ReframePanel