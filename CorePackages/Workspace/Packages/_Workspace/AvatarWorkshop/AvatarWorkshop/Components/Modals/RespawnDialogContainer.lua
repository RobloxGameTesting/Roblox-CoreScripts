local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")
local parent = AvatarWorkshop.Parent

local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)
local useSignalState = SignalsReact.useSignalState

local WorkshopWindowContext = require(AvatarWorkshop.Contexts.WorkshopWindowContext)
local getAvatarStateStore = require(AvatarWorkshop.Stores.Getters.getAvatarStateStore)
local getUiStateStore = require(AvatarWorkshop.Stores.Getters.getUiStateStore)
local RespawnDialog = require(script.Parent.RespawnDialog)
local FFlagAvatarWorkshopTelemetry = require(AvatarWorkshop.Flags.FFlagAvatarWorkshopTelemetry)
local Telemetry = require(AvatarWorkshop.Constants.Telemetry)
local sendCounter = if FFlagAvatarWorkshopTelemetry then require(AvatarWorkshop.Telemetry.sendCounter) else nil

local function RespawnDialogContainer()
	local workshopWindow = React.useContext(WorkshopWindowContext)
	local signalState = useSignalState(getAvatarStateStore)
	local signalState2 = useSignalState(getUiStateStore)
	local savingChoice, setSavingChoice = React.useState(nil)

	local ref = React.useRef(true)
	React.useEffect(function()
		ref.current = true
		return function()
			ref.current = false
		end
	end, {})

	local onClose, respawn = workshopWindow.onClose, workshopWindow.respawn

	local respawnEnabled = if FFlagAvatarWorkshopTelemetry then workshopWindow.respawnEnabled else nil
	local setIsRespawnDialogOpen = signalState2.setIsRespawnDialogOpen

	local callback = React.useCallback(function()
		setIsRespawnDialogOpen(false)
	end, { setIsRespawnDialogOpen })

	local ref2 = React.useRef(false)

	local callback2 = React.useCallback(function(kind)
		if ref2.current then
			return
		end
		ref2.current = true
		if FFlagAvatarWorkshopTelemetry then
			sendCounter(Telemetry.Counters.RespawnChoice, {
				choice = if kind == "Respawn" then Telemetry.RespawnChoices.Respawn else Telemetry.RespawnChoices.Later,
				respawnEnabled = tostring(respawnEnabled),
			})
		end
		setSavingChoice(kind)

		task.spawn(function()
			local saved = signalState.save()
			ref2.current = false
			if ref.current then
				setSavingChoice(nil)
				if saved then
					callback()
					onClose()
				end
			end
			if saved and kind == "Respawn" then
				respawn()
			end
		end)
	end, { signalState, callback, onClose, respawn, respawnEnabled })

	local onRespawn = React.useCallback(function()
		callback2("Respawn")
	end, { callback2 })

	local onDefer = React.useCallback(function()
		callback2("Defer")
	end, { callback2 })

	local onClose2 = React.useCallback(function()
		if not ref2.current then
			if FFlagAvatarWorkshopTelemetry then
				sendCounter(Telemetry.Counters.RespawnChoice, {
					choice = Telemetry.RespawnChoices.Dismissed,
					respawnEnabled = tostring(respawnEnabled),
				})
			end
			callback()
		end
	end, { callback, respawnEnabled })

	return React.createElement(RespawnDialog, {
		respawnEnabled = workshopWindow.respawnEnabled,
		savingChoice = savingChoice,
		onRespawn = onRespawn,
		onDefer = onDefer,
		onClose = onClose2,
	})
end

return RespawnDialogContainer