local InExperienceSideSheet = script:FindFirstAncestor("InExperienceSideSheet")

local parent = InExperienceSideSheet.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)

local View = Foundation.View

local GetIntegrationsStore = require(InExperienceSideSheet.Stores.GetIntegrationsStore)
local UnibarItem = require(InExperienceSideSheet.Components.UnibarItem)

local function getIntegrations(p)
	local integrationsStore = GetIntegrationsStore(p)
	return integrationsStore.getUnibarIntegrations(p)
end

local function UnibarList(props)
	local signalState = SignalsReact.useSignalState(getIntegrations)

	if #signalState == 0 then
		return nil
	end

	local children = {}

	for layoutOrder, state in signalState do
		children[state.id] = React.createElement(UnibarItem, {
			label = state.integration.label,
			layoutOrder = layoutOrder,
			onActivated = state.activated,
			icon = state.component,
			notification = state.integration.notification,
			disableGamepadDirections = if layoutOrder == 1 then { left = true } else nil,
		})
	end

	return React.createElement(View, {
		tag = "auto-xy row gap-xsmall align-y-center",
		LayoutOrder = props.layoutOrder,
	}, children)
end

return React.memo(UnibarList)