local InExperienceSideSheet = script:FindFirstAncestor("InExperienceSideSheet")
local parent = InExperienceSideSheet.Parent

local Chrome = require(parent.Chrome)
local Foundation = require(parent.Foundation)
local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local View = Foundation.View

local Flags = require(InExperienceSideSheet.Flags)
local FFlagKeepSideSheetOpenBesideMenu = Flags.FFlagKeepSideSheetOpenBesideMenu

local function SideSheetWidgetList(props)
	local signalState = SignalsReact.useSignalState(props.integrationsGetter)

	if #signalState == 0 then
		return nil
	end

	local children = {}

	for layoutOrder, state in signalState do
		children[state.id] = React.createElement(state.component, {
			layoutOrder = layoutOrder,
			placement = props.placement,
			sideSheetOpenBehavior =
				if FFlagKeepSideSheetOpenBesideMenu then state.integration.sideSheetOpenBehavior else nil,

			firstIntegrationToFocusCallback = if layoutOrder == 1 then props.firstIntegrationToFocusCallback else nil,
		})
	end

	return React.createElement(View, {
		tag = "col size-full-0 auto-y",
		LayoutOrder = props.layoutOrder,
	}, children)
end

return React.memo(SideSheetWidgetList)