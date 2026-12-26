local CorePackages = game:GetService("CorePackages")
local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")

local Foundation = require(CorePackages.Packages.Foundation)
local React = require(CorePackages.Packages.React)
local Signals = require(CorePackages.Packages.Signals)
local SignalsReact = require(CorePackages.Packages.SignalsReact)

local DataHydration = require(CorePackages.Workspace.Packages.DataHydration)
local CoreScriptsRoactCommon = require(CorePackages.Workspace.Packages.CoreScriptsRoactCommon)
local Localization = require(CorePackages.Workspace.Packages.Localization)
local Responsive = require(CorePackages.Workspace.Packages.Responsive)

local View = Foundation.View
local getGameInfoStore = DataHydration.Game.getGameInfoStore
local Traversal = CoreScriptsRoactCommon.Traversal
local Constants = Traversal.Constants
local TeleportLeaveConfirmation = Traversal.TeleportLeaveConfirmation
local useLocalization = Localization.Hooks.useLocalization
local GetInputModeStore = Responsive.GetInputModeStore
local Input = Responsive.Input

local function TraversalLeaveConfirmation(props)
	local ref = React.useRef(nil)

	local localization = useLocalization({ previous = "CoreScripts.TopBar.Traversal.BackButtonDefault" })

	local signalState = SignalsReact.useSignalState(getGameInfoStore(false).getAndFetchGameInfo(tostring(props.universeId)).data)
	local teleportName
	local rootPlaceId
	if typeof(signalState) == "table" then
		teleportName = signalState.name
		rootPlaceId = tonumber(signalState.rootPlaceId)
	else
		teleportName = localization.previous
	end

	local callback = React.useCallback(function(_, userInputState)
		if userInputState == Enum.UserInputState.End then
			props.onCancel()
			return Enum.ContextActionResult.Sink
		end
		return Enum.ContextActionResult.Pass
	end, { props.onCancel })

	React.useEffect(function()
		local effect = Signals.createEffect(function(p)
			local lastInputType = UserInputService:GetLastInputType()
			local lastInputType2 = GetInputModeStore(p).getLastInputType(p)
			local isDirectional = lastInputType2 == Input.Directional
				or lastInputType2 == Input.Pointer and lastInputType == Enum.UserInputType.Keyboard
			if rootPlaceId ~= nil and rootPlaceId > Constants.NO_PLACE_ID then
				if isDirectional then
					ContextActionService:BindCoreAction(
						"FREEZE_CONTROLLER",
						function() end,
						false,
						Enum.UserInputType.Gamepad1
					)
					ContextActionService:BindCoreAction("EXIT_DIALOG", callback, false, Enum.KeyCode.ButtonB)
					GuiService.SelectedCoreObject = ref.current
				end
			elseif isDirectional then
				ContextActionService:UnbindCoreAction("FREEZE_CONTROLLER")
				ContextActionService:UnbindCoreAction("EXIT_DIALOG")
			end
		end)
		return function()
			effect()
		end
	end, { rootPlaceId })

	return props.isDialogOpen and rootPlaceId and React.createElement("ScreenGui", {
		DisplayOrder = 10,
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	}, {
		NoEscapeZone = React.createElement(View, {
			tag = "auto-xy size-full",
			selectionGroup = {
				SelectionBehaviorUp = Enum.SelectionBehavior.Stop,
				SelectionBehaviorDown = Enum.SelectionBehavior.Stop,
				SelectionBehaviorLeft = Enum.SelectionBehavior.Stop,
				SelectionBehaviorRight = Enum.SelectionBehavior.Stop,
			},
		}, {
			Dialog = React.createElement(TeleportLeaveConfirmation, {
				onCancel = props.onCancel,
				onClose = props.onClose,
				placeId = rootPlaceId,
				teleportName = teleportName,
				source = props.source,
				ref = ref,
			}),
		}),
	})
end

return React.memo(TraversalLeaveConfirmation)