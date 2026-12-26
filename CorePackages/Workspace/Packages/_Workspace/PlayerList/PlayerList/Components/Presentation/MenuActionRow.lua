local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local Foundation = require(parent.Foundation)

local View = Foundation.View
local Text = Foundation.Text
local useTokens = Foundation.Hooks.useTokens
local StateLayerAffordance = Foundation.Enums.StateLayerAffordance

local PlayerListIcon = require(Package.Common.PlayerListIcon)
local PlayerContextualMenuStore = require(Package.Common.PlayerContextualMenuStore)
local Constants = require(Package.Common.Constants)

local v = { affordance = StateLayerAffordance.Background }

local function MenuActionRow(props)
	local tokens = useTokens()
	local item = props.item
	local signalState = SignalsReact.useSignalState(PlayerContextualMenuStore.getPendingConfirmKey)

	local label
	if item.requiresConfirm == true and signalState == item.key and item.confirmLabel ~= nil then
		label = item.confirmLabel
	else
		label = item.label
	end

	local isInteractable = props.isInteractable ~= false
	local callback = React.useCallback(function()
		if not isInteractable then
			return
		end
		PlayerContextualMenuStore.activateMenuItem(item)
	end, { item, isInteractable })

	local icon
	if item.icon ~= nil then
		icon = React.createElement(PlayerListIcon, {
			icon = item.icon,
			size = tokens.Size.Size_500,
			layoutOrder = 1,
			testId = "menu-action-row-icon",
		})
	end

	local icon2
	if icon ~= nil then
		icon2 = React.createElement(
			View,
			{
				tag = "row align-x-center align-y-center size-1000-1000",
				LayoutOrder = 1,
				testId = "menu-action-row-icon-column",
			},
			{ Icon = icon }
		)
	end

	local children = {
		Icon = icon2,
		Label = React.createElement(
			View,
			{ tag = "fill auto-y", LayoutOrder = 2, testId = "menu-action-row-label-column" },
			{
				Text = React.createElement(Text, {
					Text = label,
					tag = "size-full-0 auto-y text-body-medium text-wrap text-align-x-left content-default",
					testId = "menu-action-row-label",
				}),
			}
		),
	}

	return React.createElement(View, {
		LayoutOrder = props.layoutOrder,
		onActivated = if isInteractable then callback else nil,
		ref = props.rowRef,
		tag = "row align-x-left align-y-center gap-none size-full-1000 auto-y",

		stateLayer = if isInteractable then v else nil,
		selection = Constants.SELECTABLE,
		testId = "menu-action-row",
	}, children)
end

return React.memo(MenuActionRow)