local TransientUIOverlay = script:FindFirstAncestor("TransientUIOverlay")
local parent = TransientUIOverlay.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)

local GetTransientUIOverlayStore = require(TransientUIOverlay.Stores.GetTransientUIOverlayStore)
local TransientDialog = require(TransientUIOverlay.Components.TransientDialog)
local TransientSnackbar = require(TransientUIOverlay.Components.TransientSnackbar)

local function OverlayScreen(props)
	local transientUIOverlayStore = GetTransientUIOverlayStore(false)
	local signalState = SignalsReact.useSignalState(transientUIOverlayStore.currentSnackbar)
	local signalState2 = SignalsReact.useSignalState(transientUIOverlayStore.currentDialog)
	local signalState3 = SignalsReact.useSignalState(transientUIOverlayStore.dialogPresentationId)

	local text = `Dialog-{signalState3}`

	local props2
	if signalState ~= nil then
		local clone = table.clone(signalState)
		clone.device = props.device
		props2 = clone
	end

	local props3
	if signalState2 ~= nil then
		local clone = table.clone(signalState2)
		clone.device = props.device
		props3 = clone
	end

	React.useEffect(function()
		return function()
			transientUIOverlayStore.clearSnackbar()
			transientUIOverlayStore.clearDialog()
		end
	end, { transientUIOverlayStore })

	return React.createElement("ScreenGui", {
		[React.Tag] = "data-testid=transient-ui-overlay",
		DisplayOrder = props.displayOrder or 202,
		IgnoreGuiInset = true,
		Name = "TransientUIOverlay",
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	}, {
		Snackbar = if props2 ~= nil then React.createElement(TransientSnackbar, props2) else nil,

		[text] = if props3 ~= nil then React.createElement(TransientDialog, props3) else nil,
	})
end

return OverlayScreen